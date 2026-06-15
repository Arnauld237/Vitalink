import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

/// Interface du repository d'authentification
/// 
/// Définit les opérations d'authentification disponibles
abstract class AuthRepository {
  /// Récupère l'utilisateur actuellement connecté
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  /// Stream de l'état d'authentification
  Stream<UserEntity?> get authStateChanges;

  /// Connexion avec email et mot de passe
  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
  );

  /// Inscription avec email et mot de passe
  Future<Either<Failure, UserEntity>> signUpWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  );

  /// Connexion avec numéro de téléphone (OTP)
  Future<Either<Failure, void>> signInWithPhoneNumber(
    String phoneNumber,
    void Function(String verificationId) onCodeSent,
  );

  /// Vérification du code OTP
  Future<Either<Failure, UserEntity>> verifyPhoneCode(
    String verificationId,
    String smsCode,
  );

  /// Déconnexion
  Future<Either<Failure, void>> signOut();

  /// Réinitialisation du mot de passe
  Future<Either<Failure, void>> resetPassword(String email);

  /// Mise à jour du profil utilisateur
  Future<Either<Failure, UserEntity>> updateProfile({
    String? displayName,
    String? photoURL,
  });

  /// Suppression du compte
  Future<Either<Failure, void>> deleteAccount();
}
