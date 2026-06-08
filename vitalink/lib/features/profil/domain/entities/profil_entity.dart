import 'package:equatable/equatable.dart';

/// Entité profil médical du patient
/// 
/// Contient toutes les informations médicales vitales
class ProfilEntity extends Equatable {
  final String id;
  final String userId;
  
  // Identité
  final String prenom;
  final String nom;
  final DateTime? dateNaissance;
  final String? sexe; // 'M', 'F'
  final String? photoUrl;
  
  // Informations médicales vitales
  final String? groupeSanguin; // 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  final String? rhesus; // '+', '-'
  final List<String> allergiesMedicamenteuses;
  final List<String> allergiesAlimentaires;
  final List<String> antecedentsMedicaux;
  final List<TraitementEnCours> traitementsEnCours;
  
  // Contacts
  final String? medecinTraitant;
  final String? medecinTraitantTelephone;
  final String? contactUrgenceNom;
  final String? contactUrgenceTelephone;
  final String? contactUrgenceRelation;
  
  // Pathologies chroniques
  final bool hasDiabete;
  final bool hasHypertension;
  final bool hasVIH;
  final bool hasTuberculose;
  final bool hasAsthme;
  final bool hasEpilepsie;
  final List<String> autresPathologies;
  
  // Métadonnées
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProfilEntity({
    required this.id,
    required this.userId,
    this.prenom = '',
    this.nom = '',
    this.dateNaissance,
    this.sexe,
    this.photoUrl,
    this.groupeSanguin,
    this.rhesus,
    this.allergiesMedicamenteuses = const [],
    this.allergiesAlimentaires = const [],
    this.antecedentsMedicaux = const [],
    this.traitementsEnCours = const [],
    this.medecinTraitant,
    this.medecinTraitantTelephone,
    this.contactUrgenceNom,
    this.contactUrgenceTelephone,
    this.contactUrgenceRelation,
    this.hasDiabete = false,
    this.hasHypertension = false,
    this.hasVIH = false,
    this.hasTuberculose = false,
    this.hasAsthme = false,
    this.hasEpilepsie = false,
    this.autresPathologies = const [],
    this.createdAt,
    this.updatedAt,
  });

  /// Nom complet
  String get nomComplet => '$prenom $nom'.trim();

  /// Âge calculé
  int? get age {
    if (dateNaissance == null) return null;
    final now = DateTime.now();
    int age = now.year - dateNaissance!.year;
    if (now.month < dateNaissance!.month ||
        (now.month == dateNaissance!.month && now.day < dateNaissance!.day)) {
      age--;
    }
    return age;
  }

  /// Vérifie si le profil est complet (minimum requis)
  bool get isComplet {
    return prenom.isNotEmpty &&
        nom.isNotEmpty &&
        dateNaissance != null &&
        sexe != null;
  }

  /// Vérifie si le profil est à jour (moins de 30 jours)
  bool get isAJour {
    if (updatedAt == null) return false;
    final difference = DateTime.now().difference(updatedAt!);
    return difference.inDays < 30;
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        prenom,
        nom,
        dateNaissance,
        sexe,
        photoUrl,
        groupeSanguin,
        rhesus,
        allergiesMedicamenteuses,
        allergiesAlimentaires,
        antecedentsMedicaux,
        traitementsEnCours,
        medecinTraitant,
        medecinTraitantTelephone,
        contactUrgenceNom,
        contactUrgenceTelephone,
        contactUrgenceRelation,
        hasDiabete,
        hasHypertension,
        hasVIH,
        hasTuberculose,
        hasAsthme,
        hasEpilepsie,
        autresPathologies,
        createdAt,
        updatedAt,
      ];

  ProfilEntity copyWith({
    String? id,
    String? userId,
    String? prenom,
    String? nom,
    DateTime? dateNaissance,
    String? sexe,
    String? photoUrl,
    String? groupeSanguin,
    String? rhesus,
    List<String>? allergiesMedicamenteuses,
    List<String>? allergiesAlimentaires,
    List<String>? antecedentsMedicaux,
    List<TraitementEnCours>? traitementsEnCours,
    String? medecinTraitant,
    String? medecinTraitantTelephone,
    String? contactUrgenceNom,
    String? contactUrgenceTelephone,
    String? contactUrgenceRelation,
    bool? hasDiabete,
    bool? hasHypertension,
    bool? hasVIH,
    bool? hasTuberculose,
    bool? hasAsthme,
    bool? hasEpilepsie,
    List<String>? autresPathologies,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfilEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      dateNaissance: dateNaissance ?? this.dateNaissance,
      sexe: sexe ?? this.sexe,
      photoUrl: photoUrl ?? this.photoUrl,
      groupeSanguin: groupeSanguin ?? this.groupeSanguin,
      rhesus: rhesus ?? this.rhesus,
      allergiesMedicamenteuses:
          allergiesMedicamenteuses ?? this.allergiesMedicamenteuses,
      allergiesAlimentaires:
          allergiesAlimentaires ?? this.allergiesAlimentaires,
      antecedentsMedicaux: antecedentsMedicaux ?? this.antecedentsMedicaux,
      traitementsEnCours: traitementsEnCours ?? this.traitementsEnCours,
      medecinTraitant: medecinTraitant ?? this.medecinTraitant,
      medecinTraitantTelephone:
          medecinTraitantTelephone ?? this.medecinTraitantTelephone,
      contactUrgenceNom: contactUrgenceNom ?? this.contactUrgenceNom,
      contactUrgenceTelephone:
          contactUrgenceTelephone ?? this.contactUrgenceTelephone,
      contactUrgenceRelation:
          contactUrgenceRelation ?? this.contactUrgenceRelation,
      hasDiabete: hasDiabete ?? this.hasDiabete,
      hasHypertension: hasHypertension ?? this.hasHypertension,
      hasVIH: hasVIH ?? this.hasVIH,
      hasTuberculose: hasTuberculose ?? this.hasTuberculose,
      hasAsthme: hasAsthme ?? this.hasAsthme,
      hasEpilepsie: hasEpilepsie ?? this.hasEpilepsie,
      autresPathologies: autresPathologies ?? this.autresPathologies,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// Traitement en cours
class TraitementEnCours extends Equatable {
  final String nom;
  final String? dosage;
  final String? frequence;
  final String? duree;
  final DateTime? dateDebut;

  const TraitementEnCours({
    required this.nom,
    this.dosage,
    this.frequence,
    this.duree,
    this.dateDebut,
  });

  @override
  List<Object?> get props => [nom, dosage, frequence, duree, dateDebut];

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'dosage': dosage,
      'frequence': frequence,
      'duree': duree,
      'dateDebut': dateDebut?.toIso8601String(),
    };
  }

  factory TraitementEnCours.fromJson(Map<String, dynamic> json) {
    return TraitementEnCours(
      nom: json['nom'] as String,
      dosage: json['dosage'] as String?,
      frequence: json['frequence'] as String?,
      duree: json['duree'] as String?,
      dateDebut: json['dateDebut'] != null
          ? DateTime.parse(json['dateDebut'] as String)
          : null,
    );
  }
}
