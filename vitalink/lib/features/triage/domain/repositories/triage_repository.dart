import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/triage_result.dart';

abstract class TriageRepository {
  /// Analyse les symptômes via l'API Gemini (avec fallback cache)
  Future<Either<Failure, TriageResult>> analyseSymptomes(
    String symptomes,
    Map<String, dynamic> profilPatient,
  );

  /// Récupère le dernier résultat de triage depuis le cache local
  Future<Either<Failure, TriageResult?>> getLastCachedResult();

  /// Récupère l'historique complet des triages depuis le cache
  Future<Either<Failure, List<TriageResult>>> getTriageHistory();
}
