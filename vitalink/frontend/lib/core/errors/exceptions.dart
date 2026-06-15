/// Classe de base pour toutes les exceptions
abstract class AppException implements Exception {
  final String message;
  final String? code;

  const AppException({
    required this.message,
    this.code,
  });

  @override
  String toString() => 'AppException: $message (code: $code)';
}

/// Exception réseau
class NetworkException extends AppException {
  const NetworkException({
    String message = 'Pas de connexion internet',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception serveur
class ServerException extends AppException {
  const ServerException({
    String message = 'Erreur serveur',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception de localisation
class LocationException extends AppException {
  const LocationException({
    String message = 'Impossible d\'obtenir la localisation',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception SOS
class SOSException extends AppException {
  const SOSException({
    String message = 'Erreur lors du déclenchement SOS',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception d'authentification
class AuthException extends AppException {
  const AuthException({
    String message = 'Erreur d\'authentification',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception de stockage
class StorageException extends AppException {
  const StorageException({
    String message = 'Erreur de stockage',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception de permission
class PermissionException extends AppException {
  const PermissionException({
    String message = 'Permission refusée',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception de validation
class ValidationException extends AppException {
  const ValidationException({
    String message = 'Données invalides',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception cache
class CacheException extends AppException {
  const CacheException({
    String message = 'Erreur de cache',
    String? code,
  }) : super(message: message, code: code);
}

/// Exception IA
class AIException extends AppException {
  const AIException({
    String message = 'Erreur du service IA',
    String? code,
  }) : super(message: message, code: code);
}
