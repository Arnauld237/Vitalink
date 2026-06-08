import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/sos_repository.dart';

/// Résout une alerte SOS (statut: résolu)
class ResolveAlertUseCase {
  final SOSRepository repository;

  ResolveAlertUseCase(this.repository);

  Future<Either<Failure, void>> call(String alertId) {
    return repository.resolveAlert(alertId);
  }
}
