import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:vitalink/features/triage/data/datasources/triage_remote_datasource.dart';
import 'package:vitalink/features/triage/data/models/triage_result_model.dart';
import 'package:vitalink/features/triage/domain/entities/triage_result.dart';

class MockGenerativeModel extends Mock implements GenerativeModel {}

class MockGenerateContentResponse extends Mock implements GenerateContentResponse {}

void main() {
  group('TriageRemoteDataSourceImpl - Gemini Integration', () {
    late TriageRemoteDataSourceImpl datasource;
    late MockGenerativeModel mockModel;

    setUp(() {
      mockModel = MockGenerativeModel();
      // Créer datasource avec une clé test (ne sera pas utilisée dans les mocks)
      datasource = TriageRemoteDataSourceImpl(apiKey: 'test-key');
    });

    group('analyseSymptomes', () {
      final testSymptomes = 'Fièvre depuis 3 jours, toux sèche';
      final testProfil = {
        'sexe': 'F',
        'age': 28,
        'antecedents': 'Hypertension',
        'pathologiesChroniques': 'Aucune',
        'allergies': ['Pénicilline'],
      };

      test('Parsing succès - Réponse JSON valide', () {
        final jsonResponse = {
          'niveau': 'Modéré',
          'resume': 'Symptômes suggérant une consultation médicale',
          'conseils_immediats': ['Hydratez-vous', 'Consultez un médecin'],
          'facteurs_risque': ['Fièvre persistante'],
        };

        final result = TriageResultModel.fromGeminiJson(jsonResponse, testSymptomes);

        expect(result, isNotNull);
        expect(result.niveau, TriageLevel.modere);
        expect(result.resume, isNotEmpty);
        expect(result.conseilsImmediats, isNotEmpty);
        expect(result.modelUtilise, 'gemini-1.5-flash');
      });

      test('Parsing robuste - Niveau mal formaté', () {
        final jsonResponse = {
          'niveau': 'URGENT', // Majuscule
          'resume': 'Test',
          'conseils_immediats': [],
          'facteurs_risque': [],
        };

        final result = TriageResultModel.fromGeminiJson(jsonResponse, testSymptomes);

        expect(result.niveau, TriageLevel.urgent);
      });

      test('Fallback - Champ manquant', () {
        final jsonResponse = {
          'niveau': 'Bénin',
          // 'resume' manquant - doit utiliser fallback
          'conseils_immediats': ['Conseil 1'],
        };

        final result = TriageResultModel.fromGeminiJson(jsonResponse, testSymptomes);

        expect(result.resume, isNotEmpty);
        expect(result.niveau, TriageLevel.benin);
      });

      test('Validation - Symptoms vides', () {
        expect(
          () => datasource.analyseSymptomes('', testProfil),
          throwsException,
        );
      });

      test('Parsing JSON avec markdown code blocks', () {
        final rawJson = '''
```json
{
  "niveau": "Urgent",
  "resume": "Situation critique",
  "conseils_immediats": ["Appelez 119"],
  "facteurs_risque": ["Fièvre élevée"]
}
```
''';

        final cleaned = TriageRemoteDataSourceImpl._parseGeminiResponse(rawJson)
            as Map<String, dynamic>;

        expect(cleaned['niveau'], 'Urgent');
        expect(cleaned['resume'], 'Situation critique');
      });

      test('Niveau parsing - Variantes', () {
        expect(
          TriageRemoteDataSourceImpl._parseGeminiResponse(
            '{"niveau": "urgent", "resume": "Test", "conseils_immediats": [], "facteurs_risque": []}',
          )['niveau'],
          'urgent',
        );

        final result1 = TriageResultModel.fromGeminiJson(
          {'niveau': 'urgent'},
          testSymptomes,
        );
        expect(result1.niveau, TriageLevel.urgent);

        final result2 = TriageResultModel.fromGeminiJson(
          {'niveau': 'MODÉRÉ'},
          testSymptomes,
        );
        expect(result2.niveau, TriageLevel.modere);
      });

      test('Fallback sur erreur parsing', () {
        final invalidJson = {
          'invalid': 'structure',
        };

        final result = TriageResultModel.fromGeminiJson(invalidJson, testSymptomes);

        // Doit retourner un résultat valide même si parsing échoue
        expect(result, isNotNull);
        expect(result.resume, isNotEmpty);
        expect(result.modelUtilise, 'gemini-1.5-flash-fallback');
      });

      test('Conseils par défaut selon niveau', () {
        final dataBegin = TriageResultModel.fromGeminiJson(
          {'niveau': 'Bénin'},
          testSymptomes,
        );
        expect(dataBegin.conseilsImmediats, isNotEmpty);

        final dataModerate = TriageResultModel.fromGeminiJson(
          {'niveau': 'Modéré'},
          testSymptomes,
        );
        expect(dataModerate.conseilsImmediats, isNotEmpty);

        final dataUrgent = TriageResultModel.fromGeminiJson(
          {'niveau': 'Urgent'},
          testSymptomes,
        );
        expect(dataUrgent.conseilsImmediats, isNotEmpty);
        expect(
          dataUrgent.conseilsImmediats.any((c) => c.contains('119')),
          true,
        );
      });
    });

    group('Parsing robustesse', () {
      test('JSON avec espaces extras', () {
        final json = '''
        {
          "niveau" : "Modéré" ,
          "resume" : "Test" ,
          "conseils_immediats" : [] ,
          "facteurs_risque" : []
        }
        ''';

        final parsed = TriageRemoteDataSourceImpl._parseGeminiResponse(json);
        expect(parsed['niveau'], 'Modéré');
      });

      test('Listes vides', () {
        final result = TriageResultModel.fromGeminiJson(
          {
            'niveau': 'Bénin',
            'resume': 'Test',
            'conseils_immediats': [],
            'facteurs_risque': [],
          },
          'Symptômes test',
        );

        expect(result.conseilsImmediats, isNotEmpty); // Rempli par fallback
        expect(result.facteursRisque, isEmpty);
      });
    });

    group('Profil contexte', () {
      test('Profile data intégré dans prompt', () {
        final profil = {
          'sexe': 'M',
          'age': 45,
          'antecedents': 'VIH+',
          'pathologiesChroniques': 'Diabète',
          'allergies': ['Amoxicilline', 'Érythromycine'],
        };

        // Vérifier que la fonction construit le prompt correctement
        final prompt = TriageRemoteDataSourceImpl._buildUserPrompt(
          'Fièvre',
          profil,
        );

        expect(prompt, contains('M'));
        expect(prompt, contains('45 ans'));
        expect(prompt, contains('VIH+'));
        expect(prompt, contains('Diabète'));
        expect(prompt, contains('Amoxicilline'));
      });

      test('Profil incomplet - Valeurs par défaut', () {
        final profilIncomplet = {
          'sexe': 'F',
          'age': 25,
          // antecedents manquant
        };

        final prompt = TriageRemoteDataSourceImpl._buildUserPrompt(
          'Douleur',
          profilIncomplet,
        );

        expect(prompt, contains('F'));
        expect(prompt, contains('25 ans'));
        expect(prompt, contains('Non précisé'));
      });
    });
  });
}
