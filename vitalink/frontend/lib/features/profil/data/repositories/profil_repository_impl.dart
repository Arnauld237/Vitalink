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
  Future<Either<Failure, ProfilEntity?>> getProfil() async {
    try {
      final profil = await remoteDataSource.getCurrentUserProfil();
      return Right(profil);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProfilEntity?>> getProfilByUserId(String userId) async {
    try {
      final profil = await remoteDataSource.getProfil(userId);
      return Right(profil);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProfilEntity>> createProfil(ProfilEntity profil) async {
    try {
      final model = ProfilModel.fromEntity(profil);
      final created = await remoteDataSource.createProfil(model);
      return Right(created);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProfilEntity>> updateProfil(ProfilEntity profil) async {
    try {
      final model = ProfilModel.fromEntity(profil);
      final updated = await remoteDataSource.updateProfil(model);
      return Right(updated);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProfil() async {
    try {
      await remoteDataSource.deleteProfil();
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> profilExists() async {
    try {
      final exists = await remoteDataSource.profilExists();
      return Right(exists);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Stream<ProfilEntity?> get profilStream {
    return remoteDataSource.profilStream;
  }
}
