import 'package:logger/logger.dart';
import '../../domain/entities/triage_result.dart';

class TriageResultModel extends TriageResult {
  const TriageResultModel({
    required super.id,
    required super.patientId,
    required super.date,
    required super.symptomesDecrits,
    required super.niveau,
    required super.resume,
    required super.conseilsImmediats,
    required super.facteursRisque,
    required super.modelUtilise,
  });

  factory TriageResultModel.fromGeminiJson(Map<String, dynamic> json, String symptomes) {
    try {
      final niveau = _parseNiveau(json['niveau']);
      final resume = json['resume']?.toString() ?? _getDefaultResume(niveau);
      final conseils = _parseList(json['conseils_immediats']);
      final facteurs = _parseList(json['facteurs_risque']);

      // Valider que nous avons au moins des données minimales
      if (resume.isEmpty) {
        throw Exception('Resume vide dans la réponse Gemini');
      }

      return TriageResultModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        patientId: 'current_user',
        date: DateTime.now(),
        symptomesDecrits: symptomes,
        niveau: niveau,
        resume: resume,
        conseilsImmediats: conseils,
        facteursRisque: facteurs,
        modelUtilise: 'gemini-1.5-flash',
      );
    } catch (e) {
      Logger().e('Erreur parsing Gemini response: $e');
      // Fallback: Créer une réponse par défaut en cas d'erreur
      return TriageResultModel._createFallback(symptomes, json);
    }
  }

  /// Crée une réponse de fallback si le parsing échoue
  factory TriageResultModel._createFallback(String symptomes, Map<String, dynamic> json) {
    // Essayer d'extraire au minimum le niveau
    final niveau = _parseNiveau(json['niveau'] ?? 'Modéré');

    return TriageResultModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: 'current_user',
      date: DateTime.now(),
      symptomesDecrits: symptomes,
      niveau: niveau,
      resume: _getDefaultResume(niveau),
      conseilsImmediats: _getDefaultConseils(niveau),
      facteursRisque: [],
      modelUtilise: 'gemini-1.5-flash-fallback',
    );
  }

  /// Parse la valeur "niveau" depuis la réponse Gemini
  static TriageLevel _parseNiveau(dynamic value) {
    if (value == null) return TriageLevel.modere;

    final str = value.toString().toLowerCase().trim();

    if (str.contains('urgent')) return TriageLevel.urgent;
    if (str.contains('modér')) return TriageLevel.modere;
    if (str.contains('bénin')) return TriageLevel.benin;

    // Défaut: modéré (plus sûr que bénin)
    return TriageLevel.modere;
  }

  /// Parse une liste depuis la réponse JSON
  static List<String> _parseList(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  /// Résumé par défaut selon le niveau
  static String _getDefaultResume(TriageLevel niveau) {
    switch (niveau) {
      case TriageLevel.urgent:
        return 'Les symptômes présentés nécessitent une évaluation médicale urgente. Contactez les urgences ou le 119 immédiatement.';
      case TriageLevel.modere:
        return 'Les symptômes suggèrent une consultation médicale dans les 24-48 heures. Consultez votre médecin rapidement.';
      case TriageLevel.benin:
        return 'Les symptômes semblent bénins. Continuez l\'observation et hydratez-vous. Consultez un médecin si aggravation.';
    }
  }

  /// Conseils par défaut selon le niveau
  static List<String> _getDefaultConseils(TriageLevel niveau) {
    switch (niveau) {
      case TriageLevel.urgent:
        return [
          'Appelez le 119 ou allez aux urgences immédiatement',
          'Notifiez votre médecin traitant',
          'Gardez tous les documents médicaux à portée',
        ];
      case TriageLevel.modere:
        return [
          'Prenez rendez-vous avec votre médecin dans les 24-48h',
          'Reposez-vous et hydratez-vous',
          'Notez l\'évolution de vos symptômes',
        ];
      case TriageLevel.benin:
        return [
          'Reposez-vous et hydratez-vous bien',
          'Surveillez l\'évolution des symptômes',
          'Consultez si aggravation',
        ];
    }
  }

  /// Convertit le niveau TriageLevel en string pour le stockage
  static String _niveauToString(TriageLevel niveau) {
    switch (niveau) {
      case TriageLevel.urgent:
        return 'urgent';
      case TriageLevel.modere:
        return 'modere';
      case TriageLevel.benin:
        return 'benin';
    }
  }

  /// Convertit une string en TriageLevel
  static TriageLevel _stringToNiveau(String value) {
    switch (value.toLowerCase()) {
      case 'urgent':
        return TriageLevel.urgent;
      case 'modere':
        return TriageLevel.modere;
      case 'benin':
        return TriageLevel.benin;
      default:
        return TriageLevel.modere;
    }
  }

  /// Convertit le modèle en Map pour le stockage Hive
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'date': date.toIso8601String(),
      'symptomesDecrits': symptomesDecrits,
      'niveau': _niveauToString(niveau),
      'resume': resume,
      'conseilsImmediats': conseilsImmediats,
      'facteursRisque': facteursRisque,
      'modelUtilise': modelUtilise,
    };
  }

  /// Crée un modèle depuis la réponse de l'API Django
  factory TriageResultModel.fromApiJson(Map<String, dynamic> json, String symptomes) {
    final niveau = _parseNiveau(json['niveau']);
    final resume = json['resume']?.toString() ?? _getDefaultResume(niveau);
    final conseils = _parseList(json['conseils_immediats']);
    final facteurs = _parseList(json['facteurs_risque']);

    return TriageResultModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: json['user']?.toString() ?? 'current_user',
      date: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      symptomesDecrits: symptomes,
      niveau: niveau,
      resume: resume,
      conseilsImmediats: conseils,
      facteursRisque: facteurs,
      modelUtilise: 'gemini-1.5-flash',
    );
  }

  /// Crée un modèle depuis le stockage Hive
  factory TriageResultModel.fromStorageJson(Map<String, dynamic> json) {
    return TriageResultModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: json['patientId']?.toString() ?? 'current_user',
      date: json['date'] != null ? DateTime.parse(json['date'] as String) : DateTime.now(),
      symptomesDecrits: json['symptomesDecrits']?.toString() ?? '',
      niveau: _stringToNiveau(json['niveau']?.toString() ?? 'modere'),
      resume: json['resume']?.toString() ?? _getDefaultResume(TriageLevel.modere),
      conseilsImmediats: _parseList(json['conseilsImmediats']),
      facteursRisque: _parseList(json['facteursRisque']),
      modelUtilise: json['modelUtilise']?.toString() ?? 'cache-local',
    );
  }
}
