import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'GEMINI_API_KEY', obfuscate: true)
  static final String geminiApiKey = _Env.geminiApiKey;

  @EnviedField(varName: 'AFRICAS_TALKING_API_KEY', obfuscate: true)
  static final String africasTalkingApiKey = _Env.africasTalkingApiKey;

  @EnviedField(varName: 'AFRICAS_TALKING_USERNAME', obfuscate: true)
  static final String africasTalkingUsername = _Env.africasTalkingUsername;

  @EnviedField(varName: 'GOOGLE_CLOUD_API_KEY', obfuscate: true)
  static final String googleCloudApiKey = _Env.googleCloudApiKey;

  @EnviedField(varName: 'SUPABASE_URL', obfuscate: true)
  static final String supabaseUrl = _Env.supabaseUrl;

  @EnviedField(varName: 'SUPABASE_ANON_KEY', obfuscate: true)
  static final String supabaseAnonKey = _Env.supabaseAnonKey;
}
