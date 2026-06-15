import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import 'package:vitalink/core/config/api_config.dart';
import 'package:vitalink/features/triage/data/models/triage_result_model.dart';

/// DataSource distant pour le triage médical.
/// Appelle l'API Django qui utilise Gemini en backend.
abstract class TriageRemoteDataSource {
  Future<TriageResultModel> analyseSymptomes(
    String symptomes,
    Map<String, dynamic> profilPatient,
  );
}

class TriageRemoteDataSourceImpl implements TriageRemoteDataSource {
  final Dio _httpClient;
  final FlutterSecureStorage _storage;
  final _logger = Logger();

  TriageRemoteDataSourceImpl({
    required Dio httpClient,
    required FlutterSecureStorage storage,
  })  : _httpClient = httpClient,
        _storage = storage;

  @override
  Future<TriageResultModel> analyseSymptomes(
    String symptomes,
    Map<String, dynamic> profilPatient,
  ) async {
    try {
      _logger.i('[Triage] Analyse des symptômes via API Django');

      if (symptomes.trim().isEmpty) {
        throw Exception('Les symptômes ne peuvent pas être vides');
      }

      // Récupérer le token JWT pour l'authentification
      final token = await _storage.read(key: ApiConfig.tokenKey);
      final headers = <String, dynamic>{
        'Content-Type': 'application/json',
      };
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await _httpClient.post(
        '${ApiConfig.baseUrl}${ApiConfig.triageAnalyse}',
        data: jsonEncode({
          'symptomes': symptomes,
          'profil_patient': profilPatient,
          'mode_saisie': 'texte',
        }),
        options: Options(headers: headers),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        _logger.i('[Triage] Analyse réussie: niveau=${data['niveau']}');
        return TriageResultModel.fromApiJson(data, symptomes);
      } else {
        throw Exception(
          'Erreur API Django: ${response.statusCode} ${response.data}',
        );
      }
    } on DioException catch (e) {
      _logger.e('[Triage] Erreur réseau: $e');
      if (e.response != null) {
        final message = e.response?.data?['detail'] ?? 'Erreur de connexion au serveur';
        throw Exception(message);
      }
      throw Exception('Impossible de contacter le serveur: $e');
    } catch (e) {
      _logger.e('[Triage] Erreur analyse: $e', error: e);
      rethrow;
    }
  }
}
