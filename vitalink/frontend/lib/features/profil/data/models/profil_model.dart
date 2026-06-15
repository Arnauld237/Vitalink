import '../../domain/entities/profil_entity.dart';

/// Modèle de profil pour Django API et Hive
class ProfilModel extends ProfilEntity {
  const ProfilModel({
    required super.id,
    required super.userId,
    super.prenom,
    super.nom,
    super.dateNaissance,
    super.sexe,
    super.photoUrl,
    super.groupeSanguin,
    super.rhesus,
    super.allergiesMedicamenteuses,
    super.allergiesAlimentaires,
    super.antecedentsMedicaux,
    super.traitementsEnCours,
    super.medecinTraitant,
    super.medecinTraitantTelephone,
    super.contactUrgenceNom,
    super.contactUrgenceTelephone,
    super.contactUrgenceRelation,
    super.hasDiabete,
    super.hasHypertension,
    super.hasVIH,
    super.hasTuberculose,
    super.hasAsthme,
    super.hasEpilepsie,
    super.autresPathologies,
    super.createdAt,
    super.updatedAt,
  });

  /// Crée un ProfilModel depuis une entité
  factory ProfilModel.fromEntity(ProfilEntity entity) {
    return ProfilModel(
      id: entity.id,
      userId: entity.userId,
      prenom: entity.prenom,
      nom: entity.nom,
      dateNaissance: entity.dateNaissance,
      sexe: entity.sexe,
      photoUrl: entity.photoUrl,
      groupeSanguin: entity.groupeSanguin,
      rhesus: entity.rhesus,
      allergiesMedicamenteuses: entity.allergiesMedicamenteuses,
      allergiesAlimentaires: entity.allergiesAlimentaires,
      antecedentsMedicaux: entity.antecedentsMedicaux,
      traitementsEnCours: entity.traitementsEnCours,
      medecinTraitant: entity.medecinTraitant,
      medecinTraitantTelephone: entity.medecinTraitantTelephone,
      contactUrgenceNom: entity.contactUrgenceNom,
      contactUrgenceTelephone: entity.contactUrgenceTelephone,
      contactUrgenceRelation: entity.contactUrgenceRelation,
      hasDiabete: entity.hasDiabete,
      hasHypertension: entity.hasHypertension,
      hasVIH: entity.hasVIH,
      hasTuberculose: entity.hasTuberculose,
      hasAsthme: entity.hasAsthme,
      hasEpilepsie: entity.hasEpilepsie,
      autresPathologies: entity.autresPathologies,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// Crée un ProfilModel depuis JSON (Django API)
  factory ProfilModel.fromJson(Map<String, dynamic> json) {
    return ProfilModel(
      id: json['id'] as String,
      userId: json['user_id'] as String? ?? '',
      prenom: json['prenom'] as String? ?? '',
      nom: json['nom'] as String? ?? '',
      dateNaissance: json['date_naissance'] != null
          ? DateTime.parse(json['date_naissance'] as String)
          : null,
      sexe: json['sexe'] as String?,
      photoUrl: json['photo_url'] as String?,
      groupeSanguin: json['groupe_sanguin'] as String?,
      rhesus: json['rhesus'] as String?,
      allergiesMedicamenteuses:
          (json['allergies_medicamenteuses'] as List<dynamic>?)?.cast<String>() ?? [],
      allergiesAlimentaires:
          (json['allergies_alimentaires'] as List<dynamic>?)?.cast<String>() ?? [],
      antecedentsMedicaux:
          (json['antecedents_medicaux'] as List<dynamic>?)?.cast<String>() ?? [],
      traitementsEnCours: (json['traitements_en_cours'] as List<dynamic>?)
              ?.map((e) => TraitementEnCours.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      medecinTraitant: json['medecin_traitant'] as String?,
      medecinTraitantTelephone: json['medecin_traitant_telephone'] as String?,
      contactUrgenceNom: json['contact_urgence_nom'] as String?,
      contactUrgenceTelephone: json['contact_urgence_telephone'] as String?,
      contactUrgenceRelation: json['contact_urgence_relation'] as String?,
      hasDiabete: json['has_diabete'] as bool? ?? false,
      hasHypertension: json['has_hypertension'] as bool? ?? false,
      hasVIH: json['has_vih'] as bool? ?? false,
      hasTuberculose: json['has_tuberculose'] as bool? ?? false,
      hasAsthme: json['has_asthme'] as bool? ?? false,
      hasEpilepsie: json['has_epilepsie'] as bool? ?? false,
      autresPathologies: (json['autres_pathologies'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  /// Convertit en Map pour Django API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'prenom': prenom,
      'nom': nom,
      'date_naissance': dateNaissance?.toIso8601String(),
      'sexe': sexe,
      'photo_url': photoUrl,
      'groupe_sanguin': groupeSanguin,
      'rhesus': rhesus,
      'allergies_medicamenteuses': allergiesMedicamenteuses,
      'allergies_alimentaires': allergiesAlimentaires,
      'antecedents_medicaux': antecedentsMedicaux,
      'traitements_en_cours':
          traitementsEnCours.map((t) => t.toJson()).toList(),
      'medecin_traitant': medecinTraitant,
      'medecin_traitant_telephone': medecinTraitantTelephone,
      'contact_urgence_nom': contactUrgenceNom,
      'contact_urgence_telephone': contactUrgenceTelephone,
      'contact_urgence_relation': contactUrgenceRelation,
      'has_diabete': hasDiabete,
      'has_hypertension': hasHypertension,
      'has_vih': hasVIH,
      'has_tuberculose': hasTuberculose,
      'has_asthme': hasAsthme,
      'has_epilepsie': hasEpilepsie,
      'autres_pathologies': autresPathologies,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Crée un ProfilModel depuis Hive
  factory ProfilModel.fromHive(Map<dynamic, dynamic> data) {
    return ProfilModel(
      id: data['id'] as String,
      userId: data['userId'] as String,
      prenom: data['prenom'] as String? ?? '',
      nom: data['nom'] as String? ?? '',
      dateNaissance: data['dateNaissance'] != null
          ? DateTime.parse(data['dateNaissance'] as String)
          : null,
      sexe: data['sexe'] as String?,
      photoUrl: data['photoUrl'] as String?,
      groupeSanguin: data['groupeSanguin'] as String?,
      rhesus: data['rhesus'] as String?,
      allergiesMedicamenteuses:
          (data['allergiesMedicamenteuses'] as List<dynamic>?)?.cast<String>() ?? [],
      allergiesAlimentaires:
          (data['allergiesAlimentaires'] as List<dynamic>?)?.cast<String>() ?? [],
      antecedentsMedicaux:
          (data['antecedentsMedicaux'] as List<dynamic>?)?.cast<String>() ?? [],
      traitementsEnCours: (data['traitementsEnCours'] as List<dynamic>?)
              ?.map((e) => TraitementEnCours.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList() ??
          [],
      medecinTraitant: data['medecinTraitant'] as String?,
      medecinTraitantTelephone: data['medecinTraitantTelephone'] as String?,
      contactUrgenceNom: data['contactUrgenceNom'] as String?,
      contactUrgenceTelephone: data['contactUrgenceTelephone'] as String?,
      contactUrgenceRelation: data['contactUrgenceRelation'] as String?,
      hasDiabete: data['hasDiabete'] as bool? ?? false,
      hasHypertension: data['hasHypertension'] as bool? ?? false,
      hasVIH: data['hasVIH'] as bool? ?? false,
      hasTuberculose: data['hasTuberculose'] as bool? ?? false,
      hasAsthme: data['hasAsthme'] as bool? ?? false,
      hasEpilepsie: data['hasEpilepsie'] as bool? ?? false,
      autresPathologies: (data['autresPathologies'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'] as String)
          : null,
      updatedAt: data['updatedAt'] != null
          ? DateTime.parse(data['updatedAt'] as String)
          : null,
    );
  }

  /// Convertit en Map pour Hive
  Map<String, dynamic> toHive() {
    return {
      'id': id,
      'userId': userId,
      'prenom': prenom,
      'nom': nom,
      'dateNaissance': dateNaissance?.toIso8601String(),
      'sexe': sexe,
      'photoUrl': photoUrl,
      'groupeSanguin': groupeSanguin,
      'rhesus': rhesus,
      'allergiesMedicamenteuses': allergiesMedicamenteuses,
      'allergiesAlimentaires': allergiesAlimentaires,
      'antecedentsMedicaux': antecedentsMedicaux,
      'traitementsEnCours': traitementsEnCours.map((t) => t.toJson()).toList(),
      'medecinTraitant': medecinTraitant,
      'medecinTraitantTelephone': medecinTraitantTelephone,
      'contactUrgenceNom': contactUrgenceNom,
      'contactUrgenceTelephone': contactUrgenceTelephone,
      'contactUrgenceRelation': contactUrgenceRelation,
      'hasDiabete': hasDiabete,
      'hasHypertension': hasHypertension,
      'hasVIH': hasVIH,
      'hasTuberculose': hasTuberculose,
      'hasAsthme': hasAsthme,
      'hasEpilepsie': hasEpilepsie,
      'autresPathologies': autresPathologies,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Copie avec de nouvelles valeurs
  @override
  ProfilModel copyWith({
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
    return ProfilModel(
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
