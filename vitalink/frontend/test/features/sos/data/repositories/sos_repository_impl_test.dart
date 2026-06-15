import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:vitalink/features/sos/data/datasources/sos_remote_datasource.dart';
import 'package:vitalink/features/sos/data/models/sos_alert_model.dart';
import 'package:vitalink/features/sos/data/repositories/sos_repository_impl.dart';
import 'package:vitalink/features/sos/domain/entities/sos_alert.dart';

class MockSOSRemoteDataSource extends Mock implements SOSRemoteDataSource {}

class FakeSOSAlertModel extends Fake implements SOSAlertModel {}

void main() {
  late SOSRepositoryImpl repository;
  late MockSOSRemoteDataSource mockRemoteDataSource;

  setUpAll(() {
    registerFallbackValue(FakeSOSAlertModel());
  });

  setUp(() {
    mockRemoteDataSource = MockSOSRemoteDataSource();
    repository = SOSRepositoryImpl(remoteDataSource: mockRemoteDataSource);
  });

  group('triggerEmergency', () {
    final tSOSAlert = SOSAlert(
      id: '1',
      patientId: 'user123',
      patientPrenom: 'Amina',
      patientGroupeSanguin: 'O+',
      patientAllergies: const ['Pénicilline'],
      patientTraitements: const [],
      latitude: 3.8667,
      longitude: 11.5167,
      geohash: 's001',
      rayon: 50,
      statut: SOSStatus.actif,
      declencheA: DateTime.now(),
      repondants: const [],
    );

    test('should return alert ID when successful', () async {
      // arrange
      when(() => mockRemoteDataSource.triggerEmergency(any()))
          .thenAnswer((_) async => 'new_alert_id');

      // act
      final result = await repository.triggerEmergency(tSOSAlert);

      // assert
      expect(result, const Right('new_alert_id'));
      verify(() => mockRemoteDataSource.triggerEmergency(any())).called(1);
    });
  });
}
