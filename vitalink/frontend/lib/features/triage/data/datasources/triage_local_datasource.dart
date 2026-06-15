import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import '../models/triage_result_model.dart';

/// Datasource locale Hive pour le cache des résultats de triage
///
/// Permet de consulter les derniers résultats de triage :
/// - Hors-ligne (sans connexion internet)
/// - Comme fallback si l'API Gemini échoue
/// - Pour l'historique des consultations
abstract class TriageLocalDataSource {
  /// Sauvegarde un résultat de triage dans le cache
  Future<void> saveTriageResult(TriageResultModel result);

  /// Récupère le dernier résultat de triage
  Future<TriageResultModel?> getLastTriageResult();

  /// Récupère l'historique des triages (jusqu'à 20)
  Future<List<TriageResultModel>> getTriageHistory();

  /// Vide le cache des triages
  Future<void> clearCache();

  /// Nombre de résultats en cache
  int get cacheSize;
}

class TriageLocalDataSourceImpl implements TriageLocalDataSource {
  final Box<dynamic> _box;
  final Logger _logger;

  static const String _lastResultKey = 'last_triage_result';
  static const String _historyKey = 'triage_history';
  static const int _maxHistoryItems = 20;

  TriageLocalDataSourceImpl({Box<dynamic>? box})
      : _box = box ?? Hive.box('triage_cache'),
        _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        );

  @override
  Future<void> saveTriageResult(TriageResultModel result) async {
    _logger.i('[Triage-Cache] Sauvegarde du résultat de triage');

    // Sauvegarder comme dernier résultat
    await _box.put(_lastResultKey, result.toJson());

    // Ajouter à l'historique
    final history = _getHistoryList();
    history.insert(0, result.toJson());

    // Limiter à _maxHistoryItems
    while (history.length > _maxHistoryItems) {
      history.removeLast();
    }

    await _box.put(_historyKey, history);
    _logger.i('[Triage-Cache] Résultat sauvegardé (${history.length} en historique)');
  }

  @override
  Future<TriageResultModel?> getLastTriageResult() async {
    try {
      final data = _box.get(_lastResultKey);
      if (data == null) return null;

      final json = Map<String, dynamic>.from(data as Map);
      return TriageResultModel.fromStorageJson(json);
    } catch (e) {
      _logger.w('[Triage-Cache] Erreur lecture dernier résultat: $e');
      return null;
    }
  }

  @override
  Future<List<TriageResultModel>> getTriageHistory() async {
    try {
      final historyList = _getHistoryList();
      return historyList
          .map((data) {
            try {
              return TriageResultModel.fromStorageJson(Map<String, dynamic>.from(data));
            } catch (e) {
              _logger.w('[Triage-Cache] Erreur lecture élément historique: $e');
              return null;
            }
          })
          .whereType<TriageResultModel>()
          .toList();
    } catch (e) {
      _logger.w('[Triage-Cache] Erreur lecture historique: $e');
      return [];
    }
  }

  @override
  Future<void> clearCache() async {
    await _box.delete(_lastResultKey);
    await _box.delete(_historyKey);
    _logger.i('[Triage-Cache] Cache vidé');
  }

  @override
  int get cacheSize => _getHistoryList().length;

  /// Récupère la liste d'historique depuis Hive
  List<Map<String, dynamic>> _getHistoryList() {
    final data = _box.get(_historyKey);
    if (data == null) return [];
    final list = data as List;
    return list
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}
