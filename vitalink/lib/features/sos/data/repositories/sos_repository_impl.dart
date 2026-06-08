import 'package:dartz/dartz.dart';
import 'package:logger/logger.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/sos_alert.dart';
import '../../domain/entities/user_presence.dart';
import '../../domain/repositories/sos_repository.dart';
import '../datasources/sos_remote_datasource.dart';
import '../models/sos_alert_model.dart';
import '../models/user_presence_model.dart';

class SOSRepositoryImpl implements SOSRepository {
  final SOSRemoteDataSource remoteDataSource;
  final Logger _logger;

  SOSRepositoryImpl({required this.remoteDataSource})
      : _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        );

  @override
  Future<Either<Failure, String>> triggerEmergency(SOSAlert alert) async {
    try {
      _logger.i('[SOS-Repo] Déclenchement alerte pour ${alert.patientPrenom}');

      final alertModel = SOSAlertModel(
        id: alert.id,
        patientId: alert.patientId,
        patientPrenom: alert.patientPrenom,
        patientGroupeSanguin: alert.patientGroupeSanguin,
        patientAllergies: alert.patientAllergies,
        patientTraitements: alert.patientTraitements,
        latitude: alert.latitude,
        longitude: alert.longitude,
        geohash: alert.geohash,
        rayon: alert.rayon,
        statut: alert.statut,
        declencheA: alert.declencheA,
        repondants: alert.repondants,
        passQRCodeData: alert.passQRCodeData,
      );

      final id = await remoteDataSource.triggerEmergency(alertModel);

      _logger.i('[SOS-Repo] Alerte créée avec ID: $id');
      return Right(id);
    } on LocationFailure catch (e) {
      _logger.e('[SOS-Repo] Erreur localisation: $e');
      return Left(e);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur déclenchement SOS: $e');
      return Left(SOSFailure(message: 'Erreur lors du déclenchement SOS: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updatePresence(UserPresence presence) async {
    try {
      final presenceModel = UserPresenceModel(
        userId: presence.userId,
        latitude: presence.latitude,
        longitude: presence.longitude,
        geohash: presence.geohash,
        derniereMAJ: presence.derniereMAJ,
        estDisponible: presence.estDisponible,
        roleSante: presence.roleSante,
      );
      await remoteDataSource.updatePresence(presenceModel);
      return const Right(null);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur mise à jour présence: $e');
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Stream<Either<Failure, List<SOSAlert>>> watchNearbyAlerts(String geohash) {
    return remoteDataSource.watchNearbyAlerts(geohash).map(
      (alerts) => Right<Failure, List<SOSAlert>>(alerts.cast<SOSAlert>()),
    );
  }

  @override
  Future<Either<Failure, void>> acceptAlert(String alertId, String userId) async {
    try {
      await remoteDataSource.acceptAlert(alertId, userId);
      return const Right(null);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur acceptation alerte: $e');
      return Left(SOSFailure(message: 'Impossible d\'accepter l\'alerte'));
    }
  }

  @override
  Future<Either<Failure, void>> addResponder(String alertId, String userId) async {
    try {
      await remoteDataSource.addResponder(alertId, userId);
      return const Right(null);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur ajout répondant: $e');
      return Left(SOSFailure(message: 'Impossible d\'ajouter le répondant'));
    }
  }

  @override
  Future<Either<Failure, void>> resolveAlert(String alertId) async {
    try {
      await remoteDataSource.resolveAlert(alertId);
      return const Right(null);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur résolution alerte: $e');
      return Left(SOSFailure(message: 'Impossible de résoudre l\'alerte'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelAlert(String alertId) async {
    try {
      await remoteDataSource.cancelAlert(alertId);
      return const Right(null);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur annulation alerte: $e');
      return Left(SOSFailure(message: 'Impossible d\'annuler l\'alerte'));
    }
  }

  @override
  Future<Either<Failure, List<UserPresence>>> getNearbyResponders({
    required double latitude,
    required double longitude,
    required int rayonMetres,
  }) async {
    try {
      final responders = await remoteDataSource.getNearbyResponders(
        latitude,
        longitude,
        rayonMetres,
      );
      return Right(responders.cast<UserPresence>());
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur recherche répondants: $e');
      return Left(LocationFailure(message: 'Impossible de trouver des répondants à proximité'));
    }
  }

  @override
  Future<Either<Failure, void>> updateAlertPosition({
    required String alertId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await remoteDataSource.updateAlertPosition(alertId, latitude, longitude);
      return const Right(null);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur mise à jour position alerte: $e');
      return Left(LocationFailure(message: 'Impossible de mettre à jour la position'));
    }
  }

  @override
  Future<Either<Failure, bool>> sendSMSFallback({
    required String telephone,
    required String patientPrenom,
    required double latitude,
    required double longitude,
    required String groupeSanguin,
    required List<String> allergies,
  }) async {
    try {
      final sent = await remoteDataSource.sendSMSFallback(
        telephone: telephone,
        patientPrenom: patientPrenom,
        latitude: latitude,
        longitude: longitude,
        groupeSanguin: groupeSanguin,
        allergies: allergies,
      );
      return Right(sent);
    } catch (e) {
      _logger.e('[SOS-Repo] Erreur envoi SMS fallback: $e');
      return Left(SOSFailure(message: 'Impossible d\'envoyer le SMS de secours'));
    }
  }
}
