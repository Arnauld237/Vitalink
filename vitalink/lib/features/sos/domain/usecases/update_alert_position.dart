import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/sos_repository.dart';

/// Paramètres pour la mise à jour de position d'une alerte
class UpdateAlertPositionParams {
  final String alertId;
  final double latitude;
  final double longitude;

  const UpdateAlertPositionParams({
    required this.alertId,
    required this.latitude,
    required this.longitude,
  });
}

/// Met à jour la position d'une alerte en cours (toutes les 30s)
class UpdateAlertPositionUseCase {
  final SOSRepository repository;

  UpdateAlertPositionUseCase(this.repository);

  Future<Either<Failure, void>> call(UpdateAlertPositionParams params) {
    return repository.updateAlertPosition(
      alertId: params.alertId,
      latitude: params.latitude,
      longitude: params.longitude,
    );
  }
}
