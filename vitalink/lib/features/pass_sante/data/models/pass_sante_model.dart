import 'package:vitalink/features/pass_sante/domain/entities/pass_sante.dart';

class PassSanteModel extends PassSante {
  const PassSanteModel({
    required super.patientNom,
    required super.patientPrenom,
    required super.dateNaissance,
    required super.sexe,
    required super.groupeSanguin,
    required super.allergies,
    required super.traitements,
    required super.pathologiesChroniques,
    required super.contactUrgence,
    required super.derniereMiseAJour,
  });

  factory PassSanteModel.fromJson(Map<String, dynamic> json) {
    return PassSanteModel(
      patientNom: (json['patientNom'] as String?) ?? '',
      patientPrenom: (json['patientPrenom'] as String?) ?? '',
      dateNaissance: DateTime.parse(json['dateNaissance'] as String),
      sexe: (json['sexe'] as String?) ?? '',
      groupeSanguin: (json['groupeSanguin'] as String?) ?? '',
      allergies: List<String>.from(json['allergies'] as List<dynamic>? ?? []),
      traitements: List<String>.from(json['traitements'] as List<dynamic>? ?? []),
      pathologiesChroniques: List<String>.from(json['pathologiesChroniques'] as List<dynamic>? ?? []),
      contactUrgence: Map<String, String>.from(json['contactUrgence'] as Map<String, dynamic>? ?? {}),
      derniereMiseAJour: DateTime.parse(json['derniereMiseAJour'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patientNom': patientNom,
      'patientPrenom': patientPrenom,
      'dateNaissance': dateNaissance.toIso8601String(),
      'sexe': sexe,
      'groupeSanguin': groupeSanguin,
      'allergies': allergies,
      'traitements': traitements,
      'pathologiesChroniques': pathologiesChroniques,
      'contactUrgence': contactUrgence,
      'derniereMiseAJour': derniereMiseAJour.toIso8601String(),
    };
  }
}
