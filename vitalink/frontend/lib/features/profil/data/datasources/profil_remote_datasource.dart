import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/network/dio_client.dart';
import '../models/profil_model.dart';

abstract class ProfilRemoteDataSource {
  Future<ProfilModel?> getProfil(String userId);
  Future<ProfilModel?> getCurrentUserProfil();
  Future<ProfilModel> createProfil(ProfilModel profil);
  Future<ProfilModel> updateProfil(ProfilModel profil);
  Future<void> deleteProfil();
  Future<bool> profilExists();
  Stream<ProfilModel?> get profilStream;
}

class ProfilRemoteDataSourceImpl implements ProfilRemoteDataSource {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  ProfilRemoteDataSourceImpl({
    Dio? httpClient,
    FlutterSecureStorage? storage,
  })  : _dio = httpClient ?? DioClient().dio,
        _storage = storage ?? const FlutterSecureStorage();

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
    if (data is Map<String, dynamic>) {
      return data;
    }
    return null;
  }

  @override
  Future<ProfilModel?> getProfil(String userId) async {
    try {
      final headers = await _authHeaders();
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.profilList}$userId/',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = _dataToMap(response.data);
        if (data != null) return ProfilModel.fromJson(data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<ProfilModel?> getCurrentUserProfil() async {
    try {
      final headers = await _authHeaders();
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.profilMe}',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = _dataToMap(response.data);
        if (data != null) return ProfilModel.fromJson(data);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  @override
  Future<ProfilModel> createProfil(ProfilModel profil) async {
    final headers = await _authHeaders();
    final response = await _dio.post(
      '${ApiConfig.baseUrl}${ApiConfig.profilList}',
      data: profil.toJson(),
      options: Options(headers: headers),
    );
    final data = _dataToMap(response.data);
    if (data == null) throw Exception('Réponse invalide du serveur');
    return ProfilModel.fromJson(data);
  }

  @override
  Future<ProfilModel> updateProfil(ProfilModel profil) async {
    final headers = await _authHeaders();
    final response = await _dio.patch(
      '${ApiConfig.baseUrl}${ApiConfig.profilMe}',
      data: profil.toJson(),
      options: Options(headers: headers),
    );
    final data = _dataToMap(response.data);
    if (data == null) throw Exception('Réponse invalide du serveur');
    return ProfilModel.fromJson(data);
  }

  @override
  Future<void> deleteProfil() async {
    final headers = await _authHeaders();
    await _dio.delete(
      '${ApiConfig.baseUrl}${ApiConfig.profilMe}',
      options: Options(headers: headers),
    );
  }

  @override
  Future<bool> profilExists() async {
    try {
      final profil = await getCurrentUserProfil();
      return profil != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<ProfilModel?> get profilStream {
    return Stream.periodic(const Duration(seconds: 60), (_) => null)
        .asyncMap((_) async => getCurrentUserProfil())
        .distinct();
  }
}
