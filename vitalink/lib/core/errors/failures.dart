import 'package:equatable/equatable.dart';

/// Classe de base pour toutes les failures
/// Utilisée avec Either<Failure, T> du package dartz
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

/// Failure réseau - problème de connexion internet
class NetworkFailure extends Failure {
  const NetworkFailure({
    String message = 'Erreur de connexion réseau',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure serveur - erreur côté serveur/API
class ServerFailure extends Failure {
  const ServerFailure({
    String message = 'Erreur serveur',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure de localisation - problème GPS/géolocalisation
class LocationFailure extends Failure {
  const LocationFailure({
    String message = 'Erreur de localisation',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure SOS - erreur lors du déclenchement d'urgence
class SOSFailure extends Failure {
  const SOSFailure({
    String message = 'Erreur lors du déclenchement SOS',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure d'authentification
class AuthFailure extends Failure {
  const AuthFailure({
    String message = 'Erreur d\'authentification',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure de stockage - local ou cloud
class StorageFailure extends Failure {
  const StorageFailure({
    String message = 'Erreur de stockage',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure de permission - accès refusé
class PermissionFailure extends Failure {
  const PermissionFailure({
    String message = 'Permission refusée',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure de validation - données invalides
class ValidationFailure extends Failure {
  const ValidationFailure({
    String message = 'Données invalides',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure inattendue - erreur non gérée
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    String message = 'Une erreur inattendue s\'est produite',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure IA - erreur lors de l'appel à l'API Gemini
class AIFailure extends Failure {
  const AIFailure({
    String message = 'Erreur du service d\'intelligence artificielle',
    String? code,
  }) : super(message: message, code: code);
}

/// Failure cache - erreur de lecture/écriture dans Hive
class CacheFailure extends Failure {
  const CacheFailure({
    String message = 'Erreur de cache local',
    String? code,
  }) : super(message: message, code: code);
}
