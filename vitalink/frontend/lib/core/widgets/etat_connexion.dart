import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Bannière discrète indiquant le mode hors-ligne
/// 
/// S'affiche uniquement quand l'appareil est hors-ligne
/// Disparaît automatiquement quand la connexion revient
class EtatConnexion extends StatefulWidget {
  const EtatConnexion({super.key});

  @override
  State<EtatConnexion> createState() => _EtatConnexionState();
}

class _EtatConnexionState extends State<EtatConnexion> {
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    
    // Écouter les changements de connectivité
    Connectivity().onConnectivityChanged.listen((results) {
      setState(() {
        _isOffline = results.contains(ConnectivityResult.none);
      });
    });
  }

  Future<void> _checkConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = results.contains(ConnectivityResult.none);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOffline) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: 28,
      color: AppColors.ambre,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.wifi_off,
            color: AppColors.fondBlanc,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            'Mode hors-ligne',
            style: AppTextStyles.legende(
              color: AppColors.fondBlanc,
            ),
          ),
        ],
      ),
    );
  }
}
