import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/triage_result.dart';
import '../repositories/triage_repository.dart';

class GetTriageHistoryUseCase implements UseCase<List<TriageResult>, NoParams> {
  final TriageRepository repository;

  GetTriageHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<TriageResult>>> call(NoParams params) {
    return repository.getTriageHistory();
  }
}
