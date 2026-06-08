import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/pass_sante.dart';
import '../repositories/pass_sante_repository.dart';

class SavePassSanteUseCase implements UseCase<void, PassSante> {
  final PassSanteRepository repository;

  SavePassSanteUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(PassSante params) {
    return repository.savePassSante(params);
  }
}
