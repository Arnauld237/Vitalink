import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_presence.dart';
import '../repositories/sos_repository.dart';

class UpdatePresenceUseCase implements UseCase<void, UserPresence> {
  final SOSRepository repository;

  UpdatePresenceUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UserPresence params) {
    return repository.updatePresence(params);
  }
}
