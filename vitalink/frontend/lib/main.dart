import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:vitalink/config/router/app_router.dart';
import 'package:vitalink/config/theme/app_theme.dart';
import 'package:vitalink/core/di/injection.dart';
import 'package:vitalink/core/services/tts_service.dart';
import 'package:vitalink/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:vitalink/features/profil/presentation/bloc/profil_bloc.dart';
import 'package:vitalink/features/sos/presentation/bloc/sos_bloc.dart';
import 'package:vitalink/features/triage/presentation/bloc/triage_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialiser les dépendances (GetIt)
  await configureDependencies();

  // Initialiser le service TTS
  final ttsService = getIt<TTSService>();
  await ttsService.init();
  
  // Initialiser Hive pour le stockage local (Pass Santé, Cache)
  await Hive.initFlutter();
  await Hive.openBox<dynamic>('profil');
  await Hive.openBox<dynamic>('cache');
  await Hive.openBox<dynamic>('pass_sante');
  await Hive.openBox<dynamic>('triage_cache');
  
  // Lancer la vérification d'auth et charger le profil dès le début
  getIt<AuthBloc>().add(const AuthCheckRequested());
  getIt<ProfilBloc>().add(const ProfilLoaded());
  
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
      
      // Builder pour configurer le contexte global et les Providers
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<AuthBloc>()),
            BlocProvider.value(value: getIt<SOSBloc>()),
            BlocProvider.value(value: getIt<TriageBloc>()),
            BlocProvider.value(value: getIt<ProfilBloc>()),
          ],
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
