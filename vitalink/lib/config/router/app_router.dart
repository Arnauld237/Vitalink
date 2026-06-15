import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vitalink/config/widgets/main_shell.dart';
import 'package:vitalink/core/constants/app_strings.dart';
import 'package:vitalink/core/di/injection.dart';
import 'package:vitalink/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:vitalink/features/auth/presentation/pages/login_page.dart';
import 'package:vitalink/features/auth/presentation/pages/register_page.dart';
import 'package:vitalink/features/carte_sante/presentation/pages/carte_page.dart';
import 'package:vitalink/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:vitalink/features/pass_sante/presentation/pages/pass_sante_page.dart';
import 'package:vitalink/features/pass_sante/presentation/pages/qr_scanner_page.dart';
import 'package:vitalink/features/plan_soins/presentation/pages/plan_soins_page.dart';
import 'package:vitalink/features/prevention/presentation/pages/prevention_page.dart';
import 'package:vitalink/features/profil/presentation/pages/profil_page.dart';
import 'package:vitalink/features/sos/presentation/pages/sos_page.dart';
import 'package:vitalink/features/suivi_chronique/presentation/pages/suivi_page.dart';
import 'package:vitalink/features/teleconsultation/presentation/pages/teleconsultation_page.dart';
import 'package:vitalink/features/triage/presentation/pages/triage_page.dart';

/// Clé de navigation globale pour accéder au contexte depuis n'importe où
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// Configuration de GoRouter pour VitaLink
/// 
/// Routes disponibles :
/// - /auth/login : Connexion
/// - /auth/register : Inscription
/// - / : Accueil (shell avec bottom navigation)
/// - /profil : Profil médical
/// - /triage : Triage IA
/// - /sos : Bouton SOS (accessible depuis n'importe où)
/// - /pass-sante : Pass Santé QR
/// - /carte-sante : Carte géolocalisée
/// - /suivi : Suivi chronique
/// - /teleconsultation : Téléconsultation
/// - /prevention : Prévention et alertes
/// - /plan-soins : Plan de soins
/// - /dashboard : Tableau de bord santé publique
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/auth/login',
    debugLogDiagnostics: true,
    
    routes: [
      // Routes d'authentification (hors shell)
      GoRoute(
        path: '/auth/login',
        name: AppStrings.connexion,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/auth/register',
        name: AppStrings.inscription,
        builder: (context, state) => const RegisterPage(),
      ),
      
      // Route SOS accessible directement (hors shell pour plein écran)
      GoRoute(
        path: '/sos',
        name: AppStrings.sosTitre,
        builder: (context, state) => const SOSPage(),
      ),
      
      // Route Pass Santé accessible directement
      GoRoute(
        path: '/pass-sante',
        name: AppStrings.passSanteTitre,
        builder: (context, state) => const PassSantePage(),
      ),
      GoRoute(
        path: '/pass-sante/scan',
        name: 'pass-sante-scan',
        builder: (context, state) => const QrScannerPage(),
      ),
      
      // ShellRoute pour la navigation principale avec bottom bar
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          // Accueil / Triage
          GoRoute(
            path: '/',
            name: AppStrings.accueil,
            builder: (context, state) => const TriagePage(),
          ),
          
          // Carte santé
          GoRoute(
            path: '/carte-sante',
            name: AppStrings.carteTitre,
            builder: (context, state) => const CartePage(),
          ),
          
          // Suivi chronique
          GoRoute(
            path: '/suivi',
            name: AppStrings.suiviTitre,
            builder: (context, state) => const SuiviPage(),
          ),
          
          // Téléconsultation
          GoRoute(
            path: '/teleconsultation',
            name: AppStrings.teleconsultationTitre,
            builder: (context, state) => const TeleconsultationPage(),
          ),
          
          // Profil
          GoRoute(
            path: '/profil',
            name: AppStrings.profil,
            builder: (context, state) => const ProfilPage(),
          ),
        ],
      ),
      
      // Routes additionnelles (accessibles depuis le profil ou autres)
      GoRoute(
        path: '/prevention',
        name: AppStrings.preventionTitre,
        builder: (context, state) => const PreventionPage(),
      ),
      GoRoute(
        path: '/plan-soins',
        name: AppStrings.planSoinsTitre,
        builder: (context, state) => const PlanSoinsPage(),
      ),
      GoRoute(
        path: '/dashboard',
        name: AppStrings.dashboardTitre,
        builder: (context, state) => const DashboardPage(),
      ),
    ],
    
    // Redirection si non authentifié
    redirect: (context, state) {
      // TODO(Dev): Implémenter la vérification d'authentification
      final authBloc = getIt<AuthBloc>();
      final isAuthenticated = authBloc.state is AuthAuthenticated;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      if (!isAuthenticated && !isAuthRoute) {
        return '/auth/login';
      }

      if (isAuthenticated && isAuthRoute) {
        return '/';
      }

      return null;
    },
    
    // Gestion des erreurs 404
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Page non trouvée',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              "La page ${state.uri.path} n'existe pas",
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Extension pour faciliter la navigation
extension GoRouterExtension on BuildContext {
  void goTo(String location) => GoRouter.of(this).go(location);
  void pushTo(String location) => GoRouter.of(this).push(location);
  void pop() => GoRouter.of(this).pop();
  void goNamed(String name) => GoRouter.of(this).goNamed(name);
  void pushNamed(String name) => GoRouter.of(this).pushNamed(name);
}
