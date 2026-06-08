import 'package:dartz/dartz.dart';
import 'package:logger/logger.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/triage_result.dart';
import '../../domain/repositories/triage_repository.dart';
import '../datasources/triage_local_datasource.dart';
import '../datasources/triage_remote_datasource.dart';

class TriageRepositoryImpl implements TriageRepository {
  final TriageRemoteDataSource remoteDataSource;
  final TriageLocalDataSource localDataSource;
  final Logger _logger;

  TriageRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  }) : _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        );

  @override
  Future<Either<Failure, TriageResult>> analyseSymptomes(
    String symptomes,
    Map<String, dynamic> profilPatient,
  ) async {
    try {
      // Tentative d'appel à l'API Gemini
      _logger.i('[Triage-Repo] Analyse des symptômes via API Gemini');
      final result = await remoteDataSource.analyseSymptomes(symptomes, profilPatient);

      // Sauvegarder dans le cache Hive
      try {
        await localDataSource.saveTriageResult(result);
        _logger.i('[Triage-Repo] Résultat mis en cache');
      } catch (cacheError) {
        _logger.w('[Triage-Repo] Échec sauvegarde cache: $cacheError');
      }

      return Right(result);
    } catch (e) {
      _logger.w('[Triage-Repo] API Gemini indisponible, fallback cache local: $e');

      // Fallback : essayer le cache local
      try {
        final cachedResult = await localDataSource.getLastTriageResult();
        if (cachedResult != null) {
          _logger.i('[Triage-Repo] Résultat du cache utilisé');
          return Right(cachedResult);
        }
      } catch (cacheError) {
        _logger.e('[Triage-Repo] Erreur lecture cache: $cacheError');
      }

      // Aucun cache disponible non plus
      return Left(AIFailure(
        message: 'Impossible d\'analyser les symptômes : ${e.toString()}',
      ));
    }
  }

  /// Récupère le dernier résultat depuis le cache local
  Future<Either<Failure, TriageResult?>> getLastCachedResult() async {
    try {
      final result = await localDataSource.getLastTriageResult();
      return Right(result);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  /// Récupère l'historique des triages depuis le cache
  Future<Either<Failure, List<TriageResult>>> getTriageHistory() async {
    try {
      final history = await localDataSource.getTriageHistory();
      return Right(history);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }
}
