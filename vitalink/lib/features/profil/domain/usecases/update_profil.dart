import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profil_entity.dart';
import '../repositories/profil_repository.dart';

/// Paramètres pour la mise à jour du profil
class UpdateProfilParams {
  final String? prenom;
  final String? nom;
  final DateTime? dateNaissance;
  final String? sexe;
  final String? groupeSanguin;
  final String? rhesus;
  final List<String>? allergiesMedicamenteuses;
  final List<String>? allergiesAlimentaires;
  final List<String>? antecedentsMedicaux;
  final List<TraitementEnCours>? traitementsEnCours;
  final String? medecinTraitant;
  final String? medecinTraitantTelephone;
  final String? contactUrgenceNom;
  final String? contactUrgenceTelephone;
  final String? contactUrgenceRelation;
  final bool? hasDiabete;
  final bool? hasHypertension;
  final bool? hasVIH;
  final bool? hasTuberculose;
  final bool? hasAsthme;
  final bool? hasEpilepsie;
  final List<String>? autresPathologies;

  const UpdateProfilParams({
    this.prenom,
    this.nom,
    this.dateNaissance,
    this.sexe,
    this.groupeSanguin,
    this.rhesus,
    this.allergiesMedicamenteuses,
    this.allergiesAlimentaires,
    this.antecedentsMedicaux,
    this.traitementsEnCours,
    this.medecinTraitant,
    this.medecinTraitantTelephone,
    this.contactUrgenceNom,
    this.contactUrgenceTelephone,
    this.contactUrgenceRelation,
    this.hasDiabete,
    this.hasHypertension,
    this.hasVIH,
    this.hasTuberculose,
    this.hasAsthme,
    this.hasEpilepsie,
    this.autresPathologies,
  });
}

/// UseCase : Mettre à jour le profil
class UpdateProfilUseCase extends UseCase<ProfilEntity, UpdateProfilParams> {
  final ProfilRepository repository;

  UpdateProfilUseCase(this.repository);

  @override
  Future<Either<Failure, ProfilEntity>> call(UpdateProfilParams params) async {
    // Récupérer le profil existant
    final existingResult = await repository.getProfil();
    
    return existingResult.fold(
      (failure) => Left(failure),
      (existing) async {
        if (existing == null) {
          return const Left(StorageFailure(
            message: 'Profil non trouvé',
          ));
        }

        // Créer le profil mis à jour
        final updated = existing.copyWith(
          prenom: params.prenom,
          nom: params.nom,
          dateNaissance: params.dateNaissance,
          sexe: params.sexe,
          groupeSanguin: params.groupeSanguin,
          rhesus: params.rhesus,
          allergiesMedicamenteuses: params.allergiesMedicamenteuses,
          allergiesAlimentaires: params.allergiesAlimentaires,
          antecedentsMedicaux: params.antecedentsMedicaux,
          traitementsEnCours: params.traitementsEnCours,
          medecinTraitant: params.medecinTraitant,
          medecinTraitantTelephone: params.medecinTraitantTelephone,
          contactUrgenceNom: params.contactUrgenceNom,
          contactUrgenceTelephone: params.contactUrgenceTelephone,
          contactUrgenceRelation: params.contactUrgenceRelation,
          hasDiabete: params.hasDiabete,
          hasHypertension: params.hasHypertension,
          hasVIH: params.hasVIH,
          hasTuberculose: params.hasTuberculose,
          hasAsthme: params.hasAsthme,
          hasEpilepsie: params.hasEpilepsie,
          autresPathologies: params.autresPathologies,
          updatedAt: DateTime.now(),
        );

        return repository.updateProfil(updated);
      },
    );
  }
}
