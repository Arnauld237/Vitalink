import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/triage_result.dart';
import '../repositories/triage_repository.dart';

class AnalyseSymptomesParams {
  final String symptomes;
  final Map<String, dynamic> profilPatient;

  AnalyseSymptomesParams({
    required this.symptomes,
    required this.profilPatient,
  });
}

class AnalyseSymptomesUseCase implements UseCase<TriageResult, AnalyseSymptomesParams> {
  final TriageRepository repository;

  AnalyseSymptomesUseCase(this.repository);

  @override
  Future<Either<Failure, TriageResult>> call(AnalyseSymptomesParams params) {
    return repository.analyseSymptomes(params.symptomes, params.profilPatient);
  }
}
