import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/tts_service.dart';

/// Bouton de synthèse vocale réutilisable
///
/// Affiche un icône speaker qui change selon l'état TTS:
/// - Idle: icône speaker
/// - Speaking: icône animée avec indicateur
/// - Paused: icône pause
///
/// Utilisation:
/// ```dart
/// BoutonTTS(
///   text: 'Texte à lire',
///   ttsService: getIt<TTSService>(),
/// )
/// ```
class BoutonTTS extends StatefulWidget {
  final String text;
  final TTSService ttsService;
  final double size;
  final Color? color;
  final Color? backgroundColor;
  final String? tooltip;

  const BoutonTTS({
    super.key,
    required this.text,
    required this.ttsService,
    this.size = 36,
    this.color,
    this.backgroundColor,
    this.tooltip,
  });

  @override
  State<BoutonTTS> createState() => _BoutonTTSState();
}

class _BoutonTTSState extends State<BoutonTTS>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  TTSStatus _status = TTSStatus.idle;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    // Écouter les changements de statut
    widget.ttsService.statusStream.listen((status) {
      if (mounted) {
        setState(() => _status = status);
        if (status == TTSStatus.speaking) {
          _pulseController.repeat(reverse: true);
        } else {
          _pulseController.stop();
          _pulseController.reset();
        }
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _toggleSpeak() async {
    if (_status == TTSStatus.speaking) {
      await widget.ttsService.stop();
    } else {
      await widget.ttsService.speak(widget.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonColor = widget.color ?? AppColors.bleu;
    final isSpeaking = _status == TTSStatus.speaking;

    return Tooltip(
      message: widget.tooltip ??
          (isSpeaking ? 'Arrêter la lecture' : 'Écouter'),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Transform.scale(
            scale: isSpeaking ? 1.0 + (_pulseController.value * 0.15) : 1.0,
            child: child,
          );
        },
        child: Material(
          color: widget.backgroundColor ??
              buttonColor.withOpacity(isSpeaking ? 0.15 : 0.08),
          shape: const CircleBorder(),
          child: InkWell(
            onTap: _toggleSpeak,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: EdgeInsets.all(widget.size * 0.25),
              child: Icon(
                isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                size: widget.size,
                color: isSpeaking ? AppColors.rouge : buttonColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Petit bouton TTS inline pour les textes courts
class BoutonTTSInline extends StatelessWidget {
  final String text;
  final TTSService ttsService;
  final Color? color;

  const BoutonTTSInline({
    super.key,
    required this.text,
    required this.ttsService,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => ttsService.speak(text),
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Icon(
          Icons.volume_up_rounded,
          size: 18,
          color: color ?? AppColors.bleu,
        ),
      ),
    );
  }
}
