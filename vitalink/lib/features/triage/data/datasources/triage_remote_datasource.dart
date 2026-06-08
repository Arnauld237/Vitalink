import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:logger/logger.dart';
import '../models/triage_result_model.dart';

abstract class TriageRemoteDataSource {
  Future<TriageResultModel> analyseSymptomes(String symptomes, Map<String, dynamic> profilPatient);
}

class TriageRemoteDataSourceImpl implements TriageRemoteDataSource {
  final GenerativeModel _model;
  final _logger = Logger();

  TriageRemoteDataSourceImpl({required String apiKey})
      : _model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: apiKey,
          generationConfig: GenerationConfig(
            responseMimeType: 'application/json',
            temperature: 0.3,
          ),
          systemInstruction: Content.system(_getSystemPrompt()),
        );

  @override
  Future<TriageResultModel> analyseSymptomes(
    String symptomes,
    Map<String, dynamic> profilPatient,
  ) async {
    try {
      _logger.i('[Triage] Analyse des symptômes: $symptomes');

      if (symptomes.trim().isEmpty) {
        throw Exception('Les symptômes ne peuvent pas être vides');
      }

      final userPrompt = _buildUserPrompt(symptomes, profilPatient);
      final content = [Content.text(userPrompt)];
      final response = await _model.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception('Réponse vide de Gemini');
      }

      _logger.i('[Triage] Réponse brute: ${response.text}');

      final jsonResponse = _parseGeminiResponse(response.text!);
      final result = TriageResultModel.fromGeminiJson(jsonResponse, symptomes);

      _logger.i('[Triage] Résultat: Niveau=${result.niveau}');
      return result;
    } catch (e) {
      _logger.e('[Triage] Erreur analyse: $e', error: e);
      rethrow;
    }
  }

  /// Parse la réponse Gemini et extrait le JSON valide
  static Map<String, dynamic> _parseGeminiResponse(String rawResponse) {
    try {
      String cleaned = rawResponse.trim();

      if (cleaned.startsWith('```json')) {
        cleaned = cleaned.replaceFirst('```json', '').replaceAll(RegExp(r'```$'), '');
      } else if (cleaned.startsWith('```')) {
        cleaned = cleaned.replaceFirst('```', '').replaceAll(RegExp(r'```$'), '');
      }

      cleaned = cleaned.trim();
      final json = jsonDecode(cleaned) as Map<String, dynamic>;

      if (json['niveau'] == null || json['resume'] == null) {
        throw Exception('Réponse Gemini manque des champs obligatoires');
      }

      return json;
    } catch (e) {
      throw Exception('Erreur parsing JSON Gemini: $e');
    }
  }

  /// Construit le prompt utilisateur avec contexte patient
  static String _buildUserPrompt(String symptomes, Map<String, dynamic> profilPatient) {
    final sexe = profilPatient['sexe'] ?? 'Non précisé';
    final age = profilPatient['age'] ?? 'Non précisé';
    final antecedents = profilPatient['antecedents'] ?? 'Aucun';
    final pathologies = profilPatient['pathologiesChroniques'] ?? 'Aucune';
    final allergies = profilPatient['allergies']?.join(', ') ?? 'Aucune';

    return '''
PROFIL PATIENT:
- Sexe: $sexe
- Âge: $age ans
- Antécédents: $antecedents
- Pathologies chroniques: $pathologies
- Allergies: $allergies

SYMPTÔMES DÉCRITS: $symptomes

INSTRUCTIONS:
1. Évaluer le niveau d'urgence: Bénin | Modéré | Urgent
2. En cas de doute, classer TOUJOURS Urgent
3. Prioriser les pathologies locales camerounaises (paludisme, VIH, TB, choléra, HTA, diabète)
4. Retourner EXCLUSIVEMENT ce format JSON:
{
  "niveau": "Bénin|Modéré|Urgent",
  "resume": "Résumé court de l'évaluation",
  "conseils_immediats": ["Conseil 1", "Conseil 2"],
  "facteurs_risque": ["Facteur 1", "Facteur 2"]
}
''';
  }

  /// System prompt camerounais pour Gemini
  static String _getSystemPrompt() {
    return '''
Tu es un assistant de triage médical pour VitaLink, une application de suivi médical pour les populations camerounaises.

CONTEXTE ÉPIDÉMIOLOGIQUE CAMEROUN:
- Paludisme: 35% des consultations
- VIH/SIDA: Prévalence 3,4%
- Tuberculose: Maladie importante
- Choléra: Risque saisonnier
- Hypertension artérielle: Très courant
- Diabète de type 2: En augmentation

RÔLE ET RESPONSABILITÉS:
- Tu fournis une évaluation rapide et fiable
- Tu NE poses JAMAIS de diagnostic définitif
- Tu ORIENTES uniquement par niveau: Bénin | Modéré | Urgent
- Tu recommandes toujours la consultation médicale
- Tu priorises TOUJOURS la sécurité

CRITICAL: Répondre UNIQUEMENT en JSON valide.
''';
  }
}
