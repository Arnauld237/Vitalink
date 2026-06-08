import 'dart:math';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/config/env.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/utils/geohash.dart';
import '../models/sos_alert_model.dart';
import '../models/user_presence_model.dart';

abstract class SOSRemoteDataSource {
  Future<String> triggerEmergency(SOSAlertModel alert);
  Future<void> updatePresence(UserPresenceModel presence);
  Stream<List<SOSAlertModel>> watchNearbyAlerts(String geohash);
  Future<void> acceptAlert(String alertId, String userId);
  Future<void> resolveAlert(String alertId);
  Future<void> addResponder(String alertId, String userId);
  Future<List<UserPresenceModel>> getNearbyResponders(
    double latitude,
    double longitude,
    int rayonMetres,
  );
  Future<void> updateAlertPosition(
    String alertId,
    double latitude,
    double longitude,
  );
  Future<bool> sendSMSFallback({
    required String telephone,
    required String patientPrenom,
    required double latitude,
    required double longitude,
    required String groupeSanguin,
    required List<String> allergies,
  });
  Future<void> cancelAlert(String alertId);
}

class SOSRemoteDataSourceImpl implements SOSRemoteDataSource {
  final SupabaseClient _supabase;
  final Dio _dio;
  final Logger _logger;

  SOSRemoteDataSourceImpl({
    SupabaseClient? supabaseClient,
    Dio? dioClient,
  })  : _supabase = supabaseClient ?? Supabase.instance.client,
        _dio = dioClient ?? Dio(),
        _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        );

  @override
  Future<String> triggerEmergency(SOSAlertModel alert) async {
    _logger.i('[SOS] Déclenchement alerte urgente pour ${alert.patientPrenom}');

    final response = await _supabase
        .from('sos_alerts')
        .insert(alert.toJson())
        .select()
        .single();

    final alertId = response['id'].toString();
    _logger.i('[SOS] Alerte créée avec ID: $alertId');

    // T=4s : Notification des utilisateurs proches (via Edge Function Supabase)
    try {
      await _notifyNearbyUsers(alert);
    } catch (e) {
      _logger.w('[SOS] Notification proximité échouée: $e');
    }

    return alertId;
  }

  @override
  Future<void> updatePresence(UserPresenceModel presence) async {
    await _supabase.from('user_presence').upsert(
      presence.toJson(),
      onConflict: 'user_id',
    );
  }

  @override
  Stream<List<SOSAlertModel>> watchNearbyAlerts(String geohash) {
    return _supabase
        .from('sos_alerts')
        .stream(primaryKey: ['id'])
        .eq('statut', 'actif')
        .map((list) {
          final filtered = list.where((data) {
            final alertGeohash = data['geohash'] as String? ?? '';
            // Compare les 5 premiers caractères du geohash (~4.9km)
            return alertGeohash.startsWith(geohash.substring(0, min(5, geohash.length)));
          }).map((data) => SOSAlertModel.fromJson(data)).toList();
          return filtered;
        });
  }

  @override
  Future<void> acceptAlert(String alertId, String userId) async {
    _logger.i('[SOS] Répondant $userId accepte alerte $alertId');

    // Mise à jour du statut et de l'heure de prise en charge
    await _supabase.from('sos_alerts').update({
      'statut': 'prisEnCharge',
      'pris_en_charge_a': DateTime.now().toIso8601String(),
      'pris_en_charge_par': userId,
    }).eq('id', alertId);
  }

  @override
  Future<void> addResponder(String alertId, String userId) async {
    _logger.i('[SOS] Ajout du répondant $userId à l\'alerte $alertId');

    // Utilisation d'une RPC Supabase pour ajouter à la liste
    try {
      await _supabase.rpc('add_alert_responder', params: {
        'alert_id': alertId,
        'user_id': userId,
      });
    } catch (e) {
      _logger.w('[SOS] RPC add_alert_responder échouée, fallback lecture+écriture');
      // Fallback : lire la ligne, ajouter l'user, réécrire
      final response = await _supabase
          .from('sos_alerts')
          .select('repondants')
          .eq('id', alertId)
          .single();
      final repondants = List<String>.from(
        (response['repondants'] as List<dynamic>?) ?? [],
      );
      if (!repondants.contains(userId)) {
        repondants.add(userId);
        await _supabase
            .from('sos_alerts')
            .update({'repondants': repondants})
            .eq('id', alertId);
      }
    }
  }

  @override
  Future<void> resolveAlert(String alertId) async {
    _logger.i('[SOS] Résolution de l\'alerte $alertId');
    await _supabase.from('sos_alerts').update({
      'statut': 'resolu',
    }).eq('id', alertId);
  }

  @override
  Future<List<UserPresenceModel>> getNearbyResponders(
    double latitude,
    double longitude,
    int rayonMetres,
  ) async {
    _logger.i('[SOS] Recherche répondants proches (${rayonMetres}m)');

    final geohashPrefix = Geohash.getPrefixForRadius(latitude, longitude, rayonMetres);
    final neighbors = Geohash.getNeighbors(geohashPrefix);

    // On cherche les utilisateurs dont le geohash commence par notre préfixe
    // ou celui des cellules voisines
    final allGeohashes = [geohashPrefix, ...neighbors];

    final results = <UserPresenceModel>[];
    for (final gh in allGeohashes) {
      try {
        final response = await _supabase
            .from('user_presence')
            .select()
            .gte('geohash', gh)
            .lt('geohash', '${gh}z') // bornes lexicographiques
            .eq('est_disponible', true)
            .limit(20);

        for (final data in response) {
          final user = UserPresenceModel.fromJson(data);
          final distance = Geohash.distanceMetres(
            latitude, longitude,
            user.latitude, user.longitude,
          );
          if (distance <= rayonMetres) {
            results.add(user);
          }
        }
      } catch (e) {
        _logger.w('[SOS] Erreur requête voisinage $gh: $e');
      }
    }

    // Trier par distance et dédupliquer
    results.sort((a, b) {
      final distA = Geohash.distanceMetres(latitude, longitude, a.latitude, a.longitude);
      final distB = Geohash.distanceMetres(latitude, longitude, b.latitude, b.longitude);
      return distA.compareTo(distB);
    });

    // Déduplication par userId
    final seen = <String>{};
    final unique = <UserPresenceModel>[];
    for (final user in results) {
      if (seen.add(user.userId)) {
        unique.add(user);
      }
    }

    _logger.i('[SOS] ${unique.length} répondants trouvés dans un rayon de ${rayonMetres}m');
    return unique;
  }

  @override
  Future<void> updateAlertPosition(
    String alertId,
    double latitude,
    double longitude,
  ) async {
    final geohash = Geohash.encode(latitude, longitude);
    await _supabase.from('sos_alerts').update({
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
    }).eq('id', alertId);
  }

  @override
  Future<bool> sendSMSFallback({
    required String telephone,
    required String patientPrenom,
    required double latitude,
    required double longitude,
    required String groupeSanguin,
    required List<String> allergies,
  }) async {
    _logger.w('[SOS] Envoi SMS fallback à $telephone (60s écoulées)');

    try {
      // Construction du message SMS (160 caractères max)
      final allergiesStr = allergies.isNotEmpty ? allergies.join(',') : 'Aucune';
      final message =
          'VITALINK URGENCE: $patientPrenom a besoin d\'aide. '
          'GPS: $latitude,$longitude '
          'GS:$groupeSanguin ALLERGIE:$allergiesStr. '
          'Aucun secours proche disponible.';

      // Appel à l'API Africa's Talking via Supabase Edge Function ou direct Dio
      final apiKey = Env.africasTalkingApiKey;
      final username = Env.africasTalkingUsername;

      if (apiKey.isEmpty || username.isEmpty) {
        _logger.w('[SOS] Clés Africa\'s Talking non configurées');
        return false;
      }

      await _dio.post(
        '${ApiEndpoints.africasTalkingBaseUrl}/version1/messaging',
        data: {
          'username': username,
          'to': telephone,
          'message': message,
          'from': 'VitaLink',
        },
        options: Options(
          headers: {
            'apiKey': apiKey,
            'Content-Type': 'application/x-www-form-urlencoded',
            'Accept': 'application/json',
          },
        ),
      );

      _logger.i('[SOS] SMS fallback envoyé avec succès');
      return true;
    } catch (e) {
      _logger.e('[SOS] Échec envoi SMS fallback: $e');
      return false;
    }
  }

  @override
  Future<void> cancelAlert(String alertId) async {
    _logger.i('[SOS] Annulation de l\'alerte $alertId');
    await _supabase.from('sos_alerts').update({
      'statut': 'annule',
    }).eq('id', alertId);
  }

  /// Notification des utilisateurs proches via Supabase Edge Function
  Future<void> _notifyNearbyUsers(SOSAlertModel alert) async {
    try {
      // Tente d'appeler une Edge Function Supabase pour les notifications push
      await _supabase.functions.invoke('notify-sos', body: {
        'alertId': alert.id,
        'patientPrenom': alert.patientPrenom,
        'latitude': alert.latitude,
        'longitude': alert.longitude,
        'geohash': alert.geohash,
        'rayon': alert.rayon,
      });
    } catch (e) {
      // La Edge Function peut ne pas être déployée — c'est acceptable en dev
      _logger.w('[SOS] Edge Function notify-sos non disponible: $e');
    }
  }
}
