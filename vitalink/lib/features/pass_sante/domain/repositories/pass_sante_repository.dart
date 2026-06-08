import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/pass_sante.dart';

abstract class PassSanteRepository {
  Future<Either<Failure, void>> savePassSante(PassSante pass);
  Future<Either<Failure, PassSante?>> getPassSante();
  Either<Failure, String> getQRData(PassSante pass);
}
