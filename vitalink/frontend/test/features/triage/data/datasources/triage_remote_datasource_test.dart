import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vitalink/features/triage/data/datasources/triage_remote_datasource.dart';
import 'package:vitalink/features/triage/data/models/triage_result_model.dart';
import 'package:vitalink/features/triage/domain/entities/triage_result.dart';

class MockDio extends Mock implements Dio {}

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  group('TriageRemoteDataSourceImpl - Django API Integration', () {
    late Dio httpClient;
    late FlutterSecureStorage storage;
    late TriageRemoteDataSourceImpl datasource;

    setUp(() {
      httpClient = MockDio();
      storage = MockFlutterSecureStorage();
      datasource = TriageRemoteDataSourceImpl(
        httpClient: httpClient,
        storage: storage,
      );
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

      test('Validation - Symptomes vides', () async {
        expect(
          datasource.analyseSymptomes('', testProfil),
          throwsException,
        );
      });

      test('Succès - Appel API Django', () async {
        when(() => storage.read(key: any(named: 'key')))
            .thenAnswer((_) async => 'test-token');
        when(() => httpClient.post(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        )).thenAnswer((_) async => Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 201,
          data: {
            'id': 1,
            'user': 1,
            'niveau': 'modere',
            'resume': 'Symptômes suggérant une consultation médicale',
            'conseils_immediats': ['Hydratez-vous', 'Consultez un médecin'],
            'facteurs_risque': ['Fièvre persistante'],
            'created_at': '2026-06-13T10:00:00Z',
            'symptomes': testSymptomes,
          },
        ));

        final result = await datasource.analyseSymptomes(testSymptomes, testProfil);

        expect(result, isNotNull);
        expect(result.niveau, TriageLevel.modere);
        expect(result.resume, isNotEmpty);
        expect(result.conseilsImmediats, isNotEmpty);
        expect(result.symptomesDecrits, testSymptomes);
      });

      test('Erreur réseau - Lance exception', () async {
        when(() => storage.read(key: any(named: 'key')))
            .thenAnswer((_) async => null);
        when(() => httpClient.post(
          any(),
          data: any(named: 'data'),
          options: any(named: 'options'),
        )).thenThrow(DioException(
          requestOptions: RequestOptions(path: ''),
          error: 'Connection refused',
        ));

        expect(
          datasource.analyseSymptomes(testSymptomes, testProfil),
          throwsException,
        );
      });
    });
  });

  group('TriageResultModel - Parsing API Django', () {
    final testSymptomes = 'Fièvre depuis 3 jours';

    test('fromApiJson - Réponse complète', () {
      final jsonResponse = {
        'id': 42,
        'user': 1,
        'niveau': 'modere',
        'resume': 'Symptômes modérés',
        'conseils_immediats': ['Hydratez-vous', 'Consultez un médecin'],
        'facteurs_risque': ['Fièvre'],
        'created_at': '2026-06-13T10:00:00Z',
        'symptomes': testSymptomes,
      };

      final result = TriageResultModel.fromApiJson(jsonResponse, testSymptomes);

      expect(result, isNotNull);
      expect(result.id, '42');
      expect(result.niveau, TriageLevel.modere);
      expect(result.resume, 'Symptômes modérés');
      expect(result.conseilsImmediats.length, 2);
      expect(result.facteursRisque.length, 1);
      expect(result.symptomesDecrits, testSymptomes);
      expect(result.modelUtilise, 'gemini-1.5-flash');
    });

    test('fromApiJson - Niveau Urgent', () {
      final result = TriageResultModel.fromApiJson(
        {
          'niveau': 'urgent',
          'resume': 'Urgence vitale',
          'conseils_immediats': [],
          'facteurs_risque': [],
          'created_at': '2026-06-13T10:00:00Z',
        },
        testSymptomes,
      );

      expect(result.niveau, TriageLevel.urgent);
      expect(result.conseilsImmediats, isNotEmpty); // Fallback appliqué
    });

    test('fromApiJson - Niveau Benin', () {
      final result = TriageResultModel.fromApiJson(
        {
          'niveau': 'benin',
          'resume': 'Symptômes bénins',
          'conseils_immediats': [],
          'facteurs_risque': [],
          'created_at': '2026-06-13T10:00:00Z',
        },
        testSymptomes,
      );

      expect(result.niveau, TriageLevel.benin);
    });
  });

  group('TriageResultModel - Parsing Gemini (legacy fallback)', () {
    test('fromGeminiJson - Réponse JSON valide', () {
      final jsonResponse = {
        'niveau': 'Modéré',
        'resume': 'Symptômes modérés',
        'conseils_immediats': ['Hydratez-vous'],
        'facteurs_risque': ['Fièvre persistante'],
      };

      final result = TriageResultModel.fromGeminiJson(jsonResponse, 'Fièvre');

      expect(result, isNotNull);
      expect(result.niveau, TriageLevel.modere);
      expect(result.resume, isNotEmpty);
      expect(result.modelUtilise, 'gemini-1.5-flash');
    });

    test('fromGeminiJson - Fallback sur erreur parsing', () {
      final result = TriageResultModel.fromGeminiJson(
        {'invalid': 'structure'},
        'Symptômes test',
      );

      expect(result, isNotNull);
      expect(result.resume, isNotEmpty);
      expect(result.modelUtilise, 'gemini-1.5-flash-fallback');
    });

    test('Niveau parsing - Variantes', () {
      final result1 = TriageResultModel.fromGeminiJson(
        {'niveau': 'urgent'},
        'Test',
      );
      expect(result1.niveau, TriageLevel.urgent);

      final result2 = TriageResultModel.fromGeminiJson(
        {'niveau': 'MODÉRÉ'},
        'Test',
      );
      expect(result2.niveau, TriageLevel.modere);

      final result3 = TriageResultModel.fromGeminiJson(
        {'niveau': 'BÉNIN'},
        'Test',
      );
      expect(result3.niveau, TriageLevel.benin);
    });

    test('Conseils par défaut selon niveau', () {
      final dataBegin = TriageResultModel.fromGeminiJson(
        {'niveau': 'Bénin'},
        'Test',
      );
      expect(dataBegin.conseilsImmediats, isNotEmpty);

      final dataUrgent = TriageResultModel.fromGeminiJson(
        {'niveau': 'Urgent'},
        'Test',
      );
      expect(dataUrgent.conseilsImmediats, isNotEmpty);
      expect(
        dataUrgent.conseilsImmediats.any((c) => c.contains('119')),
        true,
      );
    });
  });

  group('TriageResultModel - Storage JSON', () {
    test('toJson / fromStorageJson roundtrip', () {
      final original = TriageResultModel(
        id: '42',
        patientId: '1',
        date: DateTime(2026, 6, 13),
        symptomesDecrits: 'Fièvre',
        niveau: TriageLevel.modere,
        resume: 'Test',
        conseilsImmediats: ['Conseil 1'],
        facteursRisque: ['Facteur 1'],
        modelUtilise: 'gemini-1.5-flash',
      );

      final json = original.toJson();
      final restored = TriageResultModel.fromStorageJson(json);

      expect(restored.id, original.id);
      expect(restored.niveau, original.niveau);
      expect(restored.resume, original.resume);
      expect(restored.conseilsImmediats, original.conseilsImmediats);
    });
  });
}
