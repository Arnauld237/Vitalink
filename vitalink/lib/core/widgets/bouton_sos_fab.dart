import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/router/app_router.dart';
import '../constants/app_colors.dart';

/// Bouton SOS flottant (FAB) persistant dans le ShellRoute
/// 
/// Affiché en bas au centre de l'écran
/// Navigation directe vers la page SOS au tap
class BoutonSOSFab extends StatelessWidget {
  const BoutonSOSFab({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        context.pushTo('/sos');
      },
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.rouge,
          boxShadow: [
            BoxShadow(
              color: AppColors.rouge.withOpacity(0.4),
              blurRadius: 12,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.emergency,
          color: AppColors.fondBlanc,
          size: 32,
        ),
      ),
    );
  }
}
