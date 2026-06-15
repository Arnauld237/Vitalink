import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/config/env.dart';
import '../../../../core/network/dio_client.dart';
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
  final Dio _dio;
  final FlutterSecureStorage _storage;
  final Logger _logger;

  SOSRemoteDataSourceImpl({
    Dio? httpClient,
    FlutterSecureStorage? storage,
  })  : _dio = httpClient ?? DioClient().dio,
        _storage = storage ?? const FlutterSecureStorage(),
        _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        );

  Future<String?> _getToken() async {
    return await _storage.read(key: ApiConfig.tokenKey);
  }

  Future<Map<String, dynamic>> _authHeaders() async {
    final token = await _getToken();
    if (token != null) {
      return {'Authorization': 'Bearer $token'};
    }
    return <String, dynamic>{};
  }

  Map<String, dynamic>? _dataToMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.cast<String, dynamic>();
    }
    return null;
  }

  @override
  Future<String> triggerEmergency(SOSAlertModel alert) async {
    _logger.i('[SOS] Déclenchement alerte urgente pour ${alert.patientPrenom}');

    final headers = await _authHeaders();
    final response = await _dio.post(
      '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}',
      data: alert.toJson(),
      options: Options(headers: headers),
    );

    final data = _dataToMap(response.data);
    final alertId = data?['id']?.toString() ?? '';
    _logger.i('[SOS] Alerte créée avec ID: $alertId');

    try {
      await _notifyNearbyUsers(alert);
    } catch (e) {
      _logger.w('[SOS] Notification proximité échouée: $e');
    }

    return alertId;
  }

  @override
  Future<void> updatePresence(UserPresenceModel presence) async {
    final headers = await _authHeaders();
    await _dio.put(
      '${ApiConfig.baseUrl}${ApiConfig.sosPresence}',
      data: presence.toJson(),
      options: Options(headers: headers),
    );
  }

  @override
  Stream<List<SOSAlertModel>> watchNearbyAlerts(String geohash) {
    return Stream.periodic(const Duration(seconds: 10), (_) => null)
        .asyncMap((_) async {
          try {
            final headers = await _authHeaders();
            final response = await _dio.get(
              '${ApiConfig.baseUrl}${ApiConfig.sosAlertsNearby}',
              queryParameters: {'geohash': geohash},
              options: Options(headers: headers),
            );
            final list = response.data as List;
            return list
                .map((data) => SOSAlertModel.fromJson(data as Map<String, dynamic>))
                .toList();
          } catch (e) {
            _logger.w('[SOS] Erreur watchNearbyAlerts: $e');
            return <SOSAlertModel>[];
          }
        });
  }

  @override
  Future<void> acceptAlert(String alertId, String userId) async {
    _logger.i('[SOS] Répondant $userId accepte alerte $alertId');
    final headers = await _authHeaders();
    await _dio.post(
      '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}$alertId/accept/',
      data: {'user_id': userId},
      options: Options(headers: headers),
    );
  }

  @override
  Future<void> addResponder(String alertId, String userId) async {
    _logger.i('[SOS] Ajout du répondant $userId à l\'alerte $alertId');
    final headers = await _authHeaders();
    await _dio.post(
      '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}$alertId/respond/',
      data: {'user_id': userId},
      options: Options(headers: headers),
    );
  }

  @override
  Future<void> resolveAlert(String alertId) async {
    _logger.i('[SOS] Résolution de l\'alerte $alertId');
    final headers = await _authHeaders();
    await _dio.patch(
      '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}$alertId/',
      data: {'statut': 'resolu'},
      options: Options(headers: headers),
    );
  }

  @override
  Future<List<UserPresenceModel>> getNearbyResponders(
    double latitude,
    double longitude,
    int rayonMetres,
  ) async {
    _logger.i('[SOS] Recherche répondants proches (${rayonMetres}m)');

    final headers = await _authHeaders();
    final response = await _dio.get(
      '${ApiConfig.baseUrl}${ApiConfig.sosPresenceNearby}',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'rayon': rayonMetres,
      },
      options: Options(headers: headers),
    );

    final list = response.data as List;
    final results = list
        .map((data) => UserPresenceModel.fromJson(data as Map<String, dynamic>))
        .toList();

    _logger.i('[SOS] ${results.length} répondants trouvés');
    return results;
  }

  @override
  Future<void> updateAlertPosition(
    String alertId,
    double latitude,
    double longitude,
  ) async {
    final geohash = Geohash.encode(latitude, longitude);
    final headers = await _authHeaders();
    await _dio.patch(
      '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}$alertId/',
      data: {'latitude': latitude, 'longitude': longitude, 'geohash': geohash},
      options: Options(headers: headers),
    );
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
      final allergiesStr = allergies.isNotEmpty ? allergies.join(',') : 'Aucune';
      final message =
          'VITALINK URGENCE: $patientPrenom a besoin d\'aide. '
          'GPS: $latitude,$longitude '
          'GS:$groupeSanguin ALLERGIE:$allergiesStr. '
          'Aucun secours proche disponible.';

      final apiKey = Env.africasTalkingApiKey;
      final username = Env.africasTalkingUsername;

      if (apiKey.isEmpty || username.isEmpty) {
        _logger.w('[SOS] Clés Africa\'s Talking non configurées');
        return false;
      }

      final headers = await _authHeaders();
      await _dio.post(
        '${ApiConfig.baseUrl}/api/v1/sos/send-sms/',
        data: {'telephone': telephone, 'message': message},
        options: Options(headers: headers),
      );

      _logger.i('[SOS] SMS fallback envoyé avec succès via Django backend');
      return true;
    } catch (e) {
      _logger.e('[SOS] Échec envoi SMS fallback: $e');
      return false;
    }
  }

  @override
  Future<void> cancelAlert(String alertId) async {
    _logger.i('[SOS] Annulation de l\'alerte $alertId');
    final headers = await _authHeaders();
    await _dio.patch(
      '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}$alertId/',
      data: {'statut': 'annule'},
      options: Options(headers: headers),
    );
  }

  Future<void> _notifyNearbyUsers(SOSAlertModel alert) async {
    try {
      final headers = await _authHeaders();
      await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.sosAlerts}${alert.id}/notify/',
        options: Options(headers: headers),
      );
    } catch (e) {
      _logger.w('[SOS] Notification proximité non disponible: $e');
    }
  }
}
