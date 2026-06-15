import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/router/app_router.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Bouton SOS principal avec animation de compte à rebours
/// 
/// Comportement :
/// - Appui maintenu 3 secondes avec compte à rebours visuel
/// - Feedback haptique à chaque seconde
/// - Navigation vers la page SOS après 3 secondes
/// 
/// Utilisé dans :
/// - La page d'accueil
/// - Le drawer de navigation
/// - Les écrans d'urgence
class BoutonSOS extends StatefulWidget {
  final double size;
  final bool showLabel;

  const BoutonSOS({
    super.key,
    this.size = 120,
    this.showLabel = true,
  });

  @override
  State<BoutonSOS> createState() => _BoutonSOSState();
}

class _BoutonSOSState extends State<BoutonSOS> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _countdownController;
  late Animation<double> _pulseAnimation;
  
  bool _isPressed = false;
  int _countdown = 3;

  @override
  void initState() {
    super.initState();
    
    // Animation de pulsation
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _pulseController.repeat(reverse: true);
    
    // Animation du compte à rebours
    _countdownController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _countdownController.addListener(() {
      final newCountdown = 3 - (_countdownController.value * 3).floor();
      if (newCountdown != _countdown && newCountdown >= 0) {
        setState(() {
          _countdown = newCountdown;
        });
        // Feedback haptique à chaque seconde
        HapticFeedback.mediumImpact();
      }
    });
    
    _countdownController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerSOS();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _isPressed = true;
      _countdown = 3;
    });
    _countdownController.forward(from: 0);
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails details) {
    _cancelSOS();
  }

  void _onTapCancel() {
    _cancelSOS();
  }

  void _cancelSOS() {
    _countdownController.stop();
    _countdownController.reset();
    setState(() {
      _isPressed = false;
      _countdown = 3;
    });
  }

  void _triggerSOS() {
    HapticFeedback.heavyImpact();
    _countdownController.reset();
    setState(() {
      _isPressed = false;
      _countdown = 3;
    });
    
    // Navigation vers la page SOS
    if (mounted) {
      context.pushTo('/sos');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _isPressed ? 0.95 : _pulseAnimation.value,
            child: child,
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bouton circulaire
            Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.rouge,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.rouge.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Cercle de progression
                  if (_isPressed)
                    SizedBox(
                      width: widget.size,
                      height: widget.size,
                      child: CircularProgressIndicator(
                        value: _countdownController.value,
                        strokeWidth: 6,
                        backgroundColor: AppColors.rougeClair,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.fondBlanc,
                        ),
                      ),
                    ),
                  // Contenu
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isPressed ? Icons.warning : Icons.emergency,
                        color: AppColors.fondBlanc,
                        size: widget.size * 0.35,
                      ),
                      if (_isPressed) ...[
                        const SizedBox(height: 4),
                        Text(
                          '$_countdown',
                          style: AppTextStyles.h1(
                            color: AppColors.fondBlanc,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 4),
                        Text(
                          'SOS',
                          style: AppTextStyles.h2(
                            color: AppColors.fondBlanc,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            if (widget.showLabel) ...[
              const SizedBox(height: 12),
              Text(
                _isPressed 
                  ? 'Maintenez pour appeler' 
                  : 'Appuyez 3 sec pour SOS',
                style: AppTextStyles.legende(
                  color: _isPressed ? AppColors.rouge : AppColors.texteSecondaire,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
