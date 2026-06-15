import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/sos_alert.dart';
import '../repositories/sos_repository.dart';

class TriggerEmergencyUseCase implements UseCase<String, SOSAlert> {
  final SOSRepository repository;

  TriggerEmergencyUseCase(this.repository);

  @override
  Future<Either<Failure, String>> call(SOSAlert params) {
    return repository.triggerEmergency(params);
  }
}
