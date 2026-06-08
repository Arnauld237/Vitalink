import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Badge coloré indiquant le niveau de triage
/// 
/// Niveaux :
/// - Bénin : Vert
/// - Modéré : Ambre
/// - Urgent : Rouge
class NiveauTriageBadge extends StatelessWidget {
  final NiveauTriage niveau;
  final bool showIcon;
  final double fontSize;

  const NiveauTriageBadge({
    super.key,
    required this.niveau,
    this.showIcon = true,
    this.fontSize = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              _icon,
              color: _foregroundColor,
              size: fontSize + 2,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            _label,
            style: TextStyle(
              color: _foregroundColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color get _backgroundColor {
    switch (niveau) {
      case NiveauTriage.benin:
        return AppColors.vertClair;
      case NiveauTriage.modere:
        return AppColors.ambreClair;
      case NiveauTriage.urgent:
        return AppColors.rougeClair;
    }
  }

  Color get _foregroundColor {
    switch (niveau) {
      case NiveauTriage.benin:
        return AppColors.vert;
      case NiveauTriage.modere:
        return AppColors.ambre;
      case NiveauTriage.urgent:
        return AppColors.rouge;
    }
  }

  IconData get _icon {
    switch (niveau) {
      case NiveauTriage.benin:
        return Icons.check_circle;
      case NiveauTriage.modere:
        return Icons.warning;
      case NiveauTriage.urgent:
        return Icons.emergency;
    }
  }

  String get _label {
    switch (niveau) {
      case NiveauTriage.benin:
        return 'BÉNIN';
      case NiveauTriage.modere:
        return 'MODÉRÉ';
      case NiveauTriage.urgent:
        return 'URGENT';
    }
  }
}

/// Enum des niveaux de triage
enum NiveauTriage {
  benin,
  modere,
  urgent,
}

/// Extension pour parser le niveau depuis une string
extension NiveauTriageExtension on String {
  NiveauTriage toNiveauTriage() {
    switch (toLowerCase()) {
      case 'benin':
      case 'bénin':
        return NiveauTriage.benin;
      case 'modere':
      case 'modéré':
      case 'moderate':
        return NiveauTriage.modere;
      case 'urgent':
      case 'critical':
        return NiveauTriage.urgent;
      default:
        return NiveauTriage.benin;
    }
  }
}
