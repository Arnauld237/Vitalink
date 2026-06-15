import 'package:flutter/foundation.dart';

/// Configuration du backend Django REST API
/// Centralise tous les paramètres réseau pour le debug sur appareil physique.
class ApiConfig {
  ApiConfig._();

  /// URL de base du backend Django.
  static String baseUrl = _defaultBaseUrl;

  /// URL de base par défaut détectée
  static String get _defaultBaseUrl {
    // Priorité à la variable d'environnement
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;

    // Sur le Web, localhost est plus fiable pour le dev local
    if (kIsWeb) {
      return 'http://localhost:8000';
    }

    // IP locale pour les appareils physiques sur le réseau
    return 'http://192.168.100.182:8000';
  }

  /// Permet de changer l'URL de base au runtime (ex: après détection IP)
  static void setBaseUrl(String url) {
    ApiConfig.baseUrl = url;
  }
  static const String apiPrefix = '/api/v1';

  // Durées
  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration reconnectInterval = Duration(seconds: 5);
  static const int maxRetryAttempts = 3;
  static const Duration cacheTtl = Duration(hours: 24);

  // Points d'entrée API
  // Authentification
  static const String authLogin = '$apiPrefix/auth/login/';
  static const String authRegister = '$apiPrefix/auth/register/';
  static const String authLogout = '$apiPrefix/auth/logout/';
  static const String authMe = '$apiPrefix/auth/me/';
  static const String authPasswordReset = '$apiPrefix/auth/password-reset/';
  static const String authTokenRefresh = '$apiPrefix/auth/token/refresh/';

  // Profil
  static const String profilMe = '$apiPrefix/profiles/me/';
  static const String profilList = '$apiPrefix/profiles/';

  // SOS Alertes
  static const String sosAlerts = '$apiPrefix/sos/alerts/';
  static const String sosAlertsNearby = '$apiPrefix/sos/alerts/nearby/';
  static const String sosPresence = '$apiPrefix/sos/presence/';
  static const String sosPresenceNearby = '$apiPrefix/sos/presence/nearby/';

  // Triage
  static const String triageAnalyse = '$apiPrefix/triage/analyse/';
  static const String triageHistory = '$apiPrefix/triage/history/';

  // Carte santé (structures sanitaires)
  static const String carteStructures = '$apiPrefix/carte/structures/';
  static const String carteStructuresNearby = '$apiPrefix/carte/structures/nearby/';

  // Suivi chronique
  static const String suiviMedications = '$apiPrefix/suivi/medications/';
  static const String suiviMedicationsToday = '$apiPrefix/suivi/medications/today/';
  static const String suiviVitals = '$apiPrefix/suivi/vitals/';
  static const String suiviAppointments = '$apiPrefix/suivi/appointments/';

  // Prévention
  static const String preventionAlerts = '$apiPrefix/prevention/alerts/';
  static const String preventionVaccinations = '$apiPrefix/prevention/vaccinations/';
  static const String preventionTips = '$apiPrefix/prevention/tips/';

  // Plans de soins
  static const String carePlans = '$apiPrefix/plans-de-soins/';

  // Téléconsultation
  static const String teleconsultationSessions = '$apiPrefix/teleconsultation/sessions/';

  // Dashboard
  static const String dashboardStats = '$apiPrefix/dashboard/stats/';

  // Stockage du token JWT
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';

  /// Vérifie si la connexion au backend est active
  static Future<bool> checkConnection() async {
    try {
      // TODO: Implémenter avec Dio
      // final response = await Dio().get('$baseUrl$apiPrefix/health/');
      // return response.statusCode == 200;
      return true;
    } catch (_) {
      return false;
    }
  }
}
