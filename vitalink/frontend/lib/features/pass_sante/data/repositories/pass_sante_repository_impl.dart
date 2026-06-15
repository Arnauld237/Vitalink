import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/pass_sante.dart';
import '../../domain/repositories/pass_sante_repository.dart';
import '../datasources/pass_sante_local_datasource.dart';
import '../models/pass_sante_model.dart';

class PassSanteRepositoryImpl implements PassSanteRepository {
  final PassSanteLocalDataSource localDataSource;

  PassSanteRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, void>> savePassSante(PassSante pass) async {
    try {
      final model = PassSanteModel(
        patientNom: pass.patientNom,
        patientPrenom: pass.patientPrenom,
        dateNaissance: pass.dateNaissance,
        sexe: pass.sexe,
        groupeSanguin: pass.groupeSanguin,
        allergies: pass.allergies,
        traitements: pass.traitements,
        pathologiesChroniques: pass.pathologiesChroniques,
        contactUrgence: pass.contactUrgence,
        derniereMiseAJour: pass.derniereMiseAJour,
      );
      await localDataSource.savePassSante(model);
      return const Right(null);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PassSante?>> getPassSante() async {
    try {
      final pass = await localDataSource.getPassSante();
      return Right(pass);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }

  @override
  Either<Failure, String> getQRData(PassSante pass) {
    try {
      final model = PassSanteModel(
        patientNom: pass.patientNom,
        patientPrenom: pass.patientPrenom,
        dateNaissance: pass.dateNaissance,
        sexe: pass.sexe,
        groupeSanguin: pass.groupeSanguin,
        allergies: pass.allergies,
        traitements: pass.traitements,
        pathologiesChroniques: pass.pathologiesChroniques,
        contactUrgence: pass.contactUrgence,
        derniereMiseAJour: pass.derniereMiseAJour,
      );
      final data = localDataSource.generateQRData(model);
      return Right(data);
    } catch (e) {
      return Left(UnexpectedFailure(message: e.toString()));
    }
  }
}
