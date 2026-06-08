import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sos_alert.dart';
import '../entities/user_presence.dart';

abstract class SOSRepository {
  /// Déclenche une alerte SOS complète (T=0 à T=60s)
  /// Retourne l'ID de l'alerte créée
  Future<Either<Failure, String>> triggerEmergency(SOSAlert alert);

  /// Met à jour la position de l'utilisateur dans user_presence
  Future<Either<Failure, void>> updatePresence(UserPresence presence);

  /// Écoute les alertes SOS actives à proximité d'un geohash
  Stream<Either<Failure, List<SOSAlert>>> watchNearbyAlerts(String geohash);

  /// Accepte une alerte SOS (pour les répondants)
  Future<Either<Failure, void>> acceptAlert(String alertId, String userId);

  /// Ajoute un répondant à la liste des répondants d'une alerte
  Future<Either<Failure, void>> addResponder(String alertId, String userId);

  /// Résout une alerte SOS (statut: résolu)
  Future<Either<Failure, void>> resolveAlert(String alertId);

  /// Annule une alerte SOS (statut: annulé)
  Future<Either<Failure, void>> cancelAlert(String alertId);

  /// Récupère les utilisateurs disponibles à proximité d'une position
  Future<Either<Failure, List<UserPresence>>> getNearbyResponders({
    required double latitude,
    required double longitude,
    required int rayonMetres,
  });

  /// Met à jour la position d'une alerte en cours (toutes les 30s)
  Future<Either<Failure, void>> updateAlertPosition({
    required String alertId,
    required double latitude,
    required double longitude,
  });

  /// Envoie un SMS de secours via Africa's Talking après 60s sans réponse
  Future<Either<Failure, bool>> sendSMSFallback({
    required String telephone,
    required String patientPrenom,
    required double latitude,
    required double longitude,
    required String groupeSanguin,
    required List<String> allergies,
  });
}
