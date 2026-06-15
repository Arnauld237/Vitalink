import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/widgets/bouton_sos_fab.dart';
import '../../core/widgets/etat_connexion.dart';

/// Shell principal de l'application avec BottomNavigationBar
/// 
/// Affiche :
/// - La barre de navigation en bas avec 5 onglets
/// - Le bouton SOS flottant (FAB) persistant
/// - L'indicateur de connexion en haut
class MainShell extends StatefulWidget {
  final Widget child;

  const MainShell({
    super.key,
    required this.child,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    switch (location) {
      case '/':
        return 0;
      case '/carte-sante':
        return 1;
      case '/suivi':
        return 2;
      case '/teleconsultation':
        return 3;
      case '/profil':
        return 4;
      default:
        return 0;
    }
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/carte-sante');
        break;
      case 2:
        context.go('/suivi');
        break;
      case 3:
        context.go('/teleconsultation');
        break;
      case 4:
        context.go('/profil');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _getCurrentIndex(context);

    return Scaffold(
      body: Column(
        children: [
          // Indicateur de connexion en haut
          const EtatConnexion(),
          // Contenu principal
          Expanded(child: widget.child),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) => _onItemTapped(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.health_and_safety_outlined),
            activeIcon: Icon(Icons.health_and_safety),
            label: 'Triage',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Carte',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.medication_outlined),
            activeIcon: Icon(Icons.medication),
            label: 'Suivi',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.video_call_outlined),
            activeIcon: Icon(Icons.video_call),
            label: 'Consult',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      // Bouton SOS flottant persistant
      floatingActionButton: const BoutonSOSFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
