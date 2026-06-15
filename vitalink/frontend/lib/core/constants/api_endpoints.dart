import 'package:vitalink/core/config/api_config.dart';

/// URLs des API externes utilisées par VitaLink
/// 
/// Toutes ces API sont 100% gratuites (Tier gratuit)
class ApiEndpoints {
  ApiEndpoints._();

  /// URL de base du backend Django.
  /// Délégue à [ApiConfig.baseUrl] pour une configuration centralisée.
  static String get baseUrl => ApiConfig.baseUrl;

  // Google Gemini AI (appelé via le backend Django)
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com';
  static const String geminiModel = 'models/gemini-1.5-flash-latest';
  
  // Nominatim (OpenStreetMap Geocoding)
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String nominatimReverse = '/reverse';
  static const String nominatimSearch = '/search';
  
  // OSRM (Open Source Routing Machine)
  static const String osrmBaseUrl = 'https://router.project-osrm.org';
  static const String osrmRoute = '/route/v1';
  
  // LibreTranslate (Traduction)
  static const String libreTranslateBaseUrl = 'https://libretranslate.de';
  static const String libreTranslate = '/translate';
  
  // Africa's Talking (SMS)
  static const String africasTalkingBaseUrl = 'https://api.africastalking.com';
  static const String africasTalkingSandbox = 'https://api.sandbox.africastalking.com';
  
  // Jitsi Meet (Téléconsultation)
  static const String jitsiMeetBaseUrl = 'https://meet.jit.si';
}

/// Clés API (à stocker dans .env et chiffrer avec envied)
class ApiKeys {
  ApiKeys._();
  
  // GEMINI_API_KEY supprimé — l'appel Gemini passe par le backend Django
  
  // Africa's Talking API Key
  static const String africasTalkingApiKey = String.fromEnvironment('AFRICAS_TALKING_API_KEY');
  static const String africasTalkingUsername = String.fromEnvironment('AFRICAS_TALKING_USERNAME');
  
  // Google Cloud TTS
  static const String googleCloudApiKey = String.fromEnvironment('GOOGLE_CLOUD_API_KEY');
}
