import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Paramètres pour l'inscription avec email
class SignUpWithEmailParams {
  final String email;
  final String password;
  final String displayName;

  const SignUpWithEmailParams({
    required this.email,
    required this.password,
    required this.displayName,
  });
}

/// UseCase : Inscription avec email et mot de passe
class SignUpWithEmailUseCase extends UseCase<UserEntity, SignUpWithEmailParams> {
  final AuthRepository repository;

  SignUpWithEmailUseCase(this.repository);

  @override
  Future<Either<Failure, UserEntity>> call(SignUpWithEmailParams params) {
    return repository.signUpWithEmailAndPassword(
      params.email,
      params.password,
      params.displayName,
    );
  }
}
