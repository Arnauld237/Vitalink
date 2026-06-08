import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/profil_entity.dart';
import '../../domain/repositories/profil_repository.dart';
import '../datasources/profil_remote_datasource.dart';
import '../models/profil_model.dart';

class ProfilRepositoryImpl implements ProfilRepository {
  final ProfilRemoteDataSource remoteDataSource;

  ProfilRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ProfilEntity?>> getProfil(String userId) async {
    try {
      final profil = await remoteDataSource.getProfil(userId);
      return Right(profil);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfil(ProfilEntity profil) async {
    try {
      // Conversion Entity -> Model si nécessaire
      // Ici ProfilModel hérite probablement de ProfilEntity
      final model = profil as ProfilModel; 
      await remoteDataSource.updateProfil(model);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
