import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profil_entity.dart';
import '../repositories/profil_repository.dart';

/// UseCase : Récupérer le profil de l'utilisateur
class GetProfilUseCase extends UseCaseWithoutParams<ProfilEntity?> {
  final ProfilRepository repository;

  GetProfilUseCase(this.repository);

  @override
  Future<Either<Failure, ProfilEntity?>> call() {
    return repository.getProfil();
  }
}
