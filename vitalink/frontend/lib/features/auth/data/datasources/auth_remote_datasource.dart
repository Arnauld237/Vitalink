import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/errors/exceptions.dart' as exc;
import '../../../../core/network/dio_client.dart';
import '../models/user_model.dart';

/// DataSource distant pour l'authentification
/// 
/// Utilise l'API Django REST
abstract class AuthRemoteDataSource {
  Future<UserModel?> getCurrentUser();
  Stream<UserModel?> get authStateChanges;
  Future<UserModel> signInWithEmailAndPassword(String email, String password);
  Future<UserModel> signUpWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  );
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<UserModel> updateProfile({String? displayName, String? photoURL});
  Future<void> deleteAccount();
}

/// Implémentation avec Django REST API
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthRemoteDataSourceImpl({
    Dio? httpClient,
    FlutterSecureStorage? storage,
  })  : _dio = httpClient ?? DioClient().dio,
        _storage = storage ?? const FlutterSecureStorage();

  Future<String?> _getToken() async {
    return await _storage.read(key: ApiConfig.tokenKey);
  }

  Future<void> _saveToken(String token) async {
    await _storage.write(key: ApiConfig.tokenKey, value: token);
  }

  Future<void> _clearToken() async {
    await _storage.delete(key: ApiConfig.tokenKey);
    await _storage.delete(key: ApiConfig.refreshTokenKey);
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

  String? _extractDetail(dynamic responseData) {
    if (responseData is Map) {
      final detail = responseData['detail'];
      if (detail is String) return detail;
      final message = responseData['message'];
      if (message is String) return message;
    }
    return null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      final headers = await _authHeaders();
      final response = await _dio.get(
        '${ApiConfig.baseUrl}${ApiConfig.authMe}',
        options: Options(headers: headers),
      );
      
      if (response.statusCode == 200) {
        final data = _dataToMap(response.data);
        if (data != null) {
          return UserModel.fromJson(data);
        }
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return null;
      throw exc.AuthException(message: 'Erreur lors de la récupération du profil');
    }
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return Stream.periodic(const Duration(seconds: 60), (_) => null)
        .asyncMap((_) async => getCurrentUser())
        .distinct();
  }

  @override
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.authLogin}',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = _dataToMap(response.data);
        if (data != null) {
          final accessToken = data['access'] as String?;
          if (accessToken != null) await _saveToken(accessToken);
          final refreshToken = data['refresh'] as String?;
          if (refreshToken != null) {
            await _storage.write(key: ApiConfig.refreshTokenKey, value: refreshToken);
          }
          final userData = data['user'] ?? data;
          if (userData is Map<String, dynamic>) {
            return UserModel.fromJson(userData);
          }
        }
      }
      throw const exc.AuthException(message: 'Échec de la connexion');
    } on DioException catch (e) {
      final msg = _extractDetail(e.response?.data) ?? 'Email ou mot de passe incorrect';
      throw exc.AuthException(message: msg);
    }
  }

  @override
  Future<UserModel> signUpWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.authRegister}',
        data: {'email': email, 'password': password, 'password_confirm': password, 'display_name': displayName},
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = _dataToMap(response.data);
        if (data != null) {
          final accessToken = data['access'] as String?;
          if (accessToken != null) await _saveToken(accessToken);
          final refreshToken = data['refresh'] as String?;
          if (refreshToken != null) {
            await _storage.write(key: ApiConfig.refreshTokenKey, value: refreshToken);
          }
          final userData = data['user'] ?? data;
          if (userData is Map<String, dynamic>) {
            return UserModel.fromJson(userData);
          }
        }
      }
      throw const exc.AuthException(message: "Échec de l'inscription");
    } on DioException catch (e) {
      final msg = _extractDetail(e.response?.data) ?? "Erreur lors de l'inscription";
      throw exc.AuthException(message: msg);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      final headers = await _authHeaders();
      await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.authLogout}',
        options: Options(headers: headers),
      );
    } catch (_) {
      // On efface le token même si la requête échoue
    } finally {
      await _clearToken();
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.authPasswordReset}',
        data: {'email': email},
      );
    } on DioException catch (e) {
      final msg = _extractDetail(e.response?.data) ?? 'Erreur lors de la réinitialisation';
      throw exc.AuthException(message: msg);
    }
  }

  @override
  Future<UserModel> updateProfile({String? displayName, String? photoURL}) async {
    try {
      final headers = await _authHeaders();
      final data = <String, dynamic>{};
      if (displayName != null) data['display_name'] = displayName;
      if (photoURL != null) data['photo_url'] = photoURL;

      final response = await _dio.patch(
        '${ApiConfig.baseUrl}${ApiConfig.authMe}',
        data: data,
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final result = _dataToMap(response.data);
        if (result != null) {
          return UserModel.fromJson(result);
        }
      }
      throw const exc.AuthException(message: 'Erreur lors de la mise à jour du profil');
    } on DioException catch (e) {
      final msg = _extractDetail(e.response?.data) ?? 'Erreur lors de la mise à jour';
      throw exc.AuthException(message: msg);
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final headers = await _authHeaders();
      await _dio.delete(
        '${ApiConfig.baseUrl}${ApiConfig.authMe}',
        options: Options(headers: headers),
      );
      await _clearToken();
    } on DioException catch (e) {
      final msg = _extractDetail(e.response?.data) ?? 'Erreur lors de la suppression du compte';
      throw exc.AuthException(message: msg);
    }
  }
}
