import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/pass_sante.dart';
import '../repositories/pass_sante_repository.dart';

class GetPassSanteUseCase implements UseCase<PassSante?, NoParams> {
  final PassSanteRepository repository;

  GetPassSanteUseCase(this.repository);

  @override
  Future<Either<Failure, PassSante?>> call(NoParams params) {
    return repository.getPassSante();
  }
}
