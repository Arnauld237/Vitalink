import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/router/app_router.dart';
import 'config/theme/app_theme.dart';
import 'core/di/injection.dart';
import 'core/config/env.dart';
import 'core/services/tts_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser Supabase
  await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
  );
  
  // Initialiser les dépendances (GetIt)
  await configureDependencies();

  // Initialiser le service TTS
  final ttsService = getIt<TTSService>();
  await ttsService.init();
  
  // Initialiser Hive pour le stockage local (Pass Santé, Cache)
  await Hive.initFlutter();
  await Hive.openBox<String>('profil');
  await Hive.openBox<String>('cache');
  await Hive.openBox<String>('pass_sante'); // Boîte spécifique pour le Pass Santé (Strictement Local)
  await Hive.openBox<String>('triage_cache'); // Boîte pour le cache des résultats de triage
  
  runApp(const VitaLinkApp());
}

/// Application principale VitaLink
class VitaLinkApp extends StatelessWidget {
  const VitaLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'VitaLink - SantéCam',
      debugShowCheckedModeBanner: false,
      
      // Router
      routerConfig: AppRouter.router,
      
      // Thème
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      
      // Localisation
      localizationsDelegates: const [
        // AppLocalizations.delegate, // TODO: Générer avec flutter gen-l10n après avoir créé les fichiers .arb
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr'), // Français (langue principale)
        Locale('en'), // Anglais
        Locale('ful'), // Fulfuldé
        Locale('pcm'), // Pidgin English
        Locale('ewo'), // Ewondo/Beti
      ],
      locale: const Locale('fr'), // Langue par défaut
      
      // Builder pour configurer le contexte global
      builder: (context, child) {
        // Gestion des erreurs globale
        ErrorWidget.builder = (errorDetails) {
          return Material(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Une erreur s\'est produite',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(errorDetails.exceptionAsString()),
                ],
              ),
            ),
          );
        };
        
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
