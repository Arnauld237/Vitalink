import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/profil_entity.dart';

/// Interface du repository de profil
abstract class ProfilRepository {
  /// Récupère le profil de l'utilisateur connecté
  Future<Either<Failure, ProfilEntity?>> getProfil();

  /// Récupère le profil par ID utilisateur
  Future<Either<Failure, ProfilEntity?>> getProfilByUserId(String userId);

  /// Crée un nouveau profil
  Future<Either<Failure, ProfilEntity>> createProfil(ProfilEntity profil);

  /// Met à jour le profil
  Future<Either<Failure, ProfilEntity>> updateProfil(ProfilEntity profil);

  /// Supprime le profil
  Future<Either<Failure, void>> deleteProfil();

  /// Vérifie si un profil existe
  Future<Either<Failure, bool>> profilExists();

  /// Stream du profil (pour les mises à jour en temps réel)
  Stream<ProfilEntity?> get profilStream;
}
