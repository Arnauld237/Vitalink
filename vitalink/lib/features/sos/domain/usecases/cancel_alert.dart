import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/sos_repository.dart';

/// Annule une alerte SOS (statut: annulé)
class CancelAlertUseCase {
  final SOSRepository repository;

  CancelAlertUseCase(this.repository);

  Future<Either<Failure, void>> call(String alertId) {
    return repository.cancelAlert(alertId);
  }
}
