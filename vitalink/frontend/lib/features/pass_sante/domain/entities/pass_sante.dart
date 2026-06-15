import 'package:equatable/equatable.dart';

/// Entité Pass Santé
class PassSante extends Equatable {
  final String patientNom;
  final String patientPrenom;
  final DateTime dateNaissance;
  final String sexe;
  final String groupeSanguin;
  final List<String> allergies;
  final List<String> traitements;
  final List<String> pathologiesChroniques;
  final Map<String, String> contactUrgence; // {'nom': ..., 'telephone': ..., 'relation': ...}
  final DateTime derniereMiseAJour;

  const PassSante({
    required this.patientNom,
    required this.patientPrenom,
    required this.dateNaissance,
    required this.sexe,
    required this.groupeSanguin,
    required this.allergies,
    required this.traitements,
    required this.pathologiesChroniques,
    required this.contactUrgence,
    required this.derniereMiseAJour,
  });

  @override
  List<Object?> get props => [
        patientNom,
        patientPrenom,
        dateNaissance,
        sexe,
        groupeSanguin,
        allergies,
        traitements,
        pathologiesChroniques,
        contactUrgence,
        derniereMiseAJour,
      ];
}
