import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Notification in-app pour la prise de médicament
/// 
/// Affiche :
/// - Nom du médicament
/// - Dosage
/// - Heure de prise
/// - Boutons pour confirmer ou reporter
class RappelMedicament extends StatelessWidget {
  final String nomMedicament;
  final String dosage;
  final String heurePrevue;
  final VoidCallback? onConfirmer;
  final VoidCallback? onReporter;

  const RappelMedicament({
    super.key,
    required this.nomMedicament,
    required this.dosage,
    required this.heurePrevue,
    this.onConfirmer,
    this.onReporter,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bleuClair,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bleu.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header avec icône et heure
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.bleu,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.medication,
                  color: AppColors.fondBlanc,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rappel de prise',
                      style: AppTextStyles.legende(),
                    ),
                    Text(
                      heurePrevue,
                      style: AppTextStyles.h3(color: AppColors.bleu),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Détails du médicament
          Text(
            nomMedicament,
            style: AppTextStyles.h2(),
          ),
          const SizedBox(height: 4),
          Text(
            dosage,
            style: AppTextStyles.corps(),
          ),
          
          const SizedBox(height: 16),
          
          // Boutons d'action
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReporter,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.texteSecondaire,
                    side: const BorderSide(color: AppColors.grisClair),
                  ),
                  child: const Text('Reporter'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: onConfirmer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.bleu,
                  ),
                  icon: const Icon(Icons.check),
                  label: const Text('Pris'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Version compacte pour la liste des rappels
class RappelMedicamentCompact extends StatelessWidget {
  final String nomMedicament;
  final String dosage;
  final String heure;
  final bool estPris;
  final VoidCallback? onTap;

  const RappelMedicamentCompact({
    super.key,
    required this.nomMedicament,
    required this.dosage,
    required this.heure,
    this.estPris = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: estPris ? AppColors.vertClair : AppColors.bleuClair,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          estPris ? Icons.check : Icons.medication,
          color: estPris ? AppColors.vert : AppColors.bleu,
        ),
      ),
      title: Text(
        nomMedicament,
        style: AppTextStyles.corpsGras(
          color: estPris ? AppColors.texteDesactive : AppColors.textePrimaire,
        ),
      ),
      subtitle: Text(
        dosage,
        style: AppTextStyles.legende(),
      ),
      trailing: Text(
        heure,
        style: AppTextStyles.corpsGras(
          color: estPris ? AppColors.vert : AppColors.bleu,
        ),
      ),
    );
  }
}
