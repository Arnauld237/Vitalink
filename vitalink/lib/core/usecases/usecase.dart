import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

/// Classe abstraite générique pour tous les UseCases
/// 
/// Type parameters:
/// - [Type] : Le type de retour en cas de succès
/// - [Params] : Le type des paramètres d'entrée
/// 
/// Exemple d'utilisation:
/// ```dart
/// class GetUserUseCase extends UseCase<User, GetUserParams> {
///   final UserRepository repository;
///   
///   GetUserUseCase(this.repository);
///   
///   @override
///   Future<Either<Failure, User>> call(GetUserParams params) {
///     return repository.getUser(params.id);
///   }
/// }
/// ```
abstract class UseCase<Type, Params> {
  /// Exécute le use case avec les paramètres fournis
  Future<Either<Failure, Type>> call(Params params);
}

/// UseCase sans paramètres
/// 
/// Exemple:
/// ```dart
/// class GetCurrentUserUseCase extends UseCaseWithoutParams<User> {
///   final UserRepository repository;
///   
///   GetCurrentUserUseCase(this.repository);
///   
///   @override
///   Future<Either<Failure, User>> call() {
///     return repository.getCurrentUser();
///   }
/// }
/// ```
abstract class UseCaseWithoutParams<Type> {
  /// Exécute le use case sans paramètres
  Future<Either<Failure, Type>> call();
}

/// Classe pour les use cases qui ne nécessitent pas de paramètres
class NoParams {
  const NoParams();
}
