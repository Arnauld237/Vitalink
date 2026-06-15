import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_endpoints.dart';

/// Résultat du géocodage Nominatim (OpenStreetMap)
class NominatimResult {
  final double latitude;
  final double longitude;
  final String displayName;
  final String type;
  final String? adresseComplete;
  final String? ville;
  final String? quartier;
  final String? pays;

  const NominatimResult({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    required this.type,
    this.adresseComplete,
    this.ville,
    this.quartier,
    this.pays,
  });

  factory NominatimResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>?;

    return NominatimResult(
      latitude: double.tryParse(json['lat']?.toString() ?? '') ?? 0.0,
      longitude: double.tryParse(json['lon']?.toString() ?? '') ?? 0.0,
      displayName: json['display_name']?.toString() ?? 'Inconnu',
      type: json['type']?.toString() ?? '',
      adresseComplete: json['display_name']?.toString(),
      ville: address?['city']?.toString() ??
          address?['town']?.toString() ??
          address?['village']?.toString(),
      quartier: address?['suburb']?.toString() ?? address?['neighbourhood']?.toString(),
      pays: address?['country']?.toString(),
    );
  }

  /// Retourne une adresse courte et lisible (priorité au quartier/ville/pays)
  String get adresseCourte {
    if (quartier != null && ville != null) return '$quartier, $ville';
    if (ville != null && pays != null) return '$ville, $pays';
    if (pays != null) return pays!;
    // Fallback: extraire les 3 premières parties du display_name
    final parts = displayName.split(',');
    if (parts.length >= 3) {
      return parts.sublist(0, 3).map((p) => p.trim()).join(', ');
    }
    return displayName;
  }
}

/// Service de géocodage utilisant Nominatim (OpenStreetMap)
///
/// API 100% gratuite, sans clé API nécessaire.
/// Limitations : 1 requête/seconde max, User-Agent requis.
class NominatimService {
  final Dio _dio;

  NominatimService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: ApiEndpoints.nominatimBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              headers: {
                'User-Agent': 'VitaLink/1.0 (health-app-cmr@vitalink.cm)',
                'Accept': 'application/json',
              },
            ));

  /// Géocodage inverse : coordonnées → adresse humaine
  ///
  /// [latitude], [longitude] en degrés décimaux
  /// Retourne l'adresse courte formatée, ou null si échec.
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.nominatimReverse,
        queryParameters: {
          'lat': latitude.toString(),
          'lon': longitude.toString(),
          'format': 'json',
          'addressdetails': 1,
          'zoom': 16, // Niveau de détail : rue/quartier
        },
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic> && response.data['display_name'] != null) {
        final result = NominatimResult.fromJson(response.data as Map<String, dynamic>);
        return result.adresseCourte;
      }
      return null;
    } on DioException catch (e) {
      debugPrint('[Nominatim] Erreur reverse geocode: $e');
      return null;
    }
  }

  /// Géocodage direct : adresse → coordonnées
  ///
  /// [query] : recherche libre (ex: "Yaoundé, Cameroun")
  /// [limit] : nombre max de résultats (défaut 5)
  Future<List<NominatimResult>> search({
    required String query,
    int limit = 5,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.nominatimSearch,
        queryParameters: {
          'q': query,
          'format': 'json',
          'addressdetails': 1,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List).map((item) {
          return NominatimResult.fromJson(item as Map<String, dynamic>);
        }).toList();
      }
      return [];
    } on DioException catch (e) {
      debugPrint('[Nominatim] Erreur search: $e');
      return [];
    }
  }
}
