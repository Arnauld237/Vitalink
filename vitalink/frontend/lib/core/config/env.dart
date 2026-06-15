import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  // GEMINI_API_KEY supprimé — l'appel Gemini passe par le backend Django

  @EnviedField(varName: 'AFRICAS_TALKING_API_KEY', obfuscate: true)
  static final String africasTalkingApiKey = _Env.africasTalkingApiKey;

  @EnviedField(varName: 'AFRICAS_TALKING_USERNAME', obfuscate: true)
  static final String africasTalkingUsername = _Env.africasTalkingUsername;

  @EnviedField(varName: 'GOOGLE_CLOUD_API_KEY', obfuscate: true)
  static final String googleCloudApiKey = _Env.googleCloudApiKey;

  // Backend Django REST API
  // Utiliser ApiConfig.baseUrl pour la configuration centralisée
  // Cette variable est conservée pour compatibilité mais ApiConfig.baseUrl
  // est la source de vérité.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );
  
  static const String apiSecretKey = String.fromEnvironment(
    'API_SECRET_KEY',
    defaultValue: 'dev-secret-key',
  );

}
