import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:logger/logger.dart';

/// Statut de la synthèse vocale
enum TTSStatus {
  idle,
  speaking,
  paused,
  error,
}

/// Service de synthèse vocale (Text-to-Speech)
///
/// Utilise le package flutter_tts qui utilise le moteur TTS natif
/// du device (Google TTS sur Android, Apple TTS sur iOS).
/// Fonctionne hors-ligne — aucune clé API requise.
class TTSService {
  final FlutterTts _flutterTts;
  final Logger _logger;

  TTSStatus _status = TTSStatus.idle;
  String _currentLanguage = 'fr-FR';
  double _speechRate = 0.5;
  double _volume = 1.0;
  double _pitch = 1.0;

  // Streams pour écouter les changements d'état
  final _statusController = StreamController<TTSStatus>.broadcast();
  final _progressController = StreamController<double>.broadcast();

  TTSService({FlutterTts? flutterTts})
      : _flutterTts = flutterTts ?? FlutterTts(),
        _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        );

  /// Stream du statut TTS
  Stream<TTSStatus> get statusStream => _statusController.stream;

  /// Stream de la progression (0.0 à 1.0)
  Stream<double> get progressStream => _progressController.stream;

  /// Statut actuel
  TTSStatus get status => _status;

  /// Langue actuelle
  String get currentLanguage => _currentLanguage;

  /// Initialise le service TTS
  Future<void> init() async {
    _logger.i('[TTS] Initialisation du service...');

    // Configurer les handlers de callbacks
    _flutterTts.setStartHandler(() {
      _status = TTSStatus.speaking;
      _statusController.add(_status);
      _logger.d('[TTS] Début de lecture');
    });

    _flutterTts.setCompletionHandler(() {
      _status = TTSStatus.idle;
      _statusController.add(_status);
      _progressController.add(1.0);
      _logger.d('[TTS] Fin de lecture');
    });

    _flutterTts.setCancelHandler(() {
      _status = TTSStatus.idle;
      _statusController.add(_status);
      _logger.d('[TTS] Lecture annulée');
    });

    _flutterTts.setPauseHandler(() {
      _status = TTSStatus.paused;
      _statusController.add(_status);
      _logger.d('[TTS] Lecture en pause');
    });

    _flutterTts.setContinueHandler(() {
      _status = TTSStatus.speaking;
      _statusController.add(_status);
      _logger.d('[TTS] Lecture reprise');
    });

    _flutterTts.setErrorHandler((dynamic message) {
      _status = TTSStatus.error;
      _statusController.add(_status);
      _logger.e('[TTS] Erreur: $message');
    });

    // Configuration par défaut
    await _flutterTts.setLanguage(_currentLanguage);
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setVolume(_volume);
    await _flutterTts.setPitch(_pitch);

    // Vérifier les langues disponibles
    try {
      final languages = await _flutterTts.getLanguages;
      _logger.i('[TTS] Langues disponibles: $languages');
    } catch (e) {
      _logger.w('[TTS] Impossible de récupérer les langues: $e');
    }

    _logger.i('[TTS] Service initialisé (langue: $_currentLanguage)');
  }

  /// Lit le texte donné à voix haute
  Future<void> speak(String text) async {
    if (text.isEmpty) {
      _logger.w('[TTS] Texte vide, rien à lire');
      return;
    }

    // Arrêter toute lecture en cours
    await stop();

    _logger.i('[TTS] Lecture: "${text.length > 50 ? '${text.substring(0, 50)}...' : text}"');
    await _flutterTts.speak(text);
  }

  /// Met en pause la lecture
  Future<void> pause() async {
    if (_status == TTSStatus.speaking) {
      await _flutterTts.pause();
    }
  }

  /// Reprend la lecture après pause
  Future<void> resume() async {
    if (_status == TTSStatus.paused) {
      await _flutterTts.speak('');
    }
  }

  /// Arrête la lecture
  Future<void> stop() async {
    await _flutterTts.stop();
    _status = TTSStatus.idle;
    _statusController.add(_status);
  }

  /// Change la langue de synthèse
  Future<void> setLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    await _flutterTts.setLanguage(languageCode);
    _logger.i('[TTS] Langue changée: $languageCode');
  }

  /// Change la vitesse de parole (0.0 à 1.0)
  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.0, 1.0);
    await _flutterTts.setSpeechRate(_speechRate);
  }

  /// Change le volume (0.0 à 1.0)
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _flutterTts.setVolume(_volume);
  }

  /// Change le pitch (0.5 à 2.0)
  Future<void> setPitch(double pitch) async {
    _pitch = pitch.clamp(0.5, 2.0);
    await _flutterTts.setPitch(_pitch);
  }

  /// Lit un résultat de triage de manière structurée
  Future<void> speakTriageResult({
    required String niveau,
    required String resume,
    required List<String> conseils,
  }) async {
    final buffer = StringBuffer();
    buffer.write('Résultat du triage. ');
    buffer.write('Niveau: $niveau. ');
    buffer.write('$resume. ');

    if (conseils.isNotEmpty) {
      buffer.write('Conseils immédiats: ');
      for (var i = 0; i < conseils.length; i++) {
        buffer.write('${i + 1}. ${conseils[i]}. ');
      }
    }

    buffer.write('Cette évaluation ne remplace pas un avis médical.');

    await speak(buffer.toString());
  }

  /// Lit les informations d'urgence SOS
  Future<void> speakSOSInfo({
    required String patientPrenom,
    required String groupeSanguin,
    required List<String> allergies,
    String? address,
  }) async {
    final buffer = StringBuffer();
    buffer.write('Alerte d\'urgence activée. ');
    buffer.write('Patient: $patientPrenom. ');
    buffer.write('Groupe sanguin: $groupeSanguin. ');

    if (allergies.isNotEmpty) {
      buffer.write('Allergies: ${allergies.join(", ")}. ');
    }

    if (address != null) {
      buffer.write('Position: $address. ');
    }

    buffer.write('Des secours ont été alertés.');

    await speak(buffer.toString());
  }

  /// Lit un message de prévention
  Future<void> speakPreventionAlert({
    required String titre,
    required String message,
    String? recommandation,
  }) async {
    final buffer = StringBuffer();
    buffer.write('Alerte de prévention. ');
    buffer.write('$titre. ');
    buffer.write('$message. ');

    if (recommandation != null) {
      buffer.write('Recommandation: $recommandation.');
    }

    await speak(buffer.toString());
  }

  /// Vérifie si le TTS est disponible
  Future<bool> isAvailable() async {
    try {
      // Tenter une opération simple pour vérifier la disponibilité
      await _flutterTts.setLanguage(_currentLanguage);
      return true;
    } catch (e) {
      _logger.w('[TTS] TTS non disponible: $e');
      return false;
    }
  }

  /// Libère les ressources
  Future<void> dispose() async {
    await stop();
    await _statusController.close();
    await _progressController.close();
    _logger.i('[TTS] Service libéré');
  }
}
