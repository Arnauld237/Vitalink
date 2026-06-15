import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../profil/presentation/bloc/profil_bloc.dart';
import '../../../profil/domain/entities/profil_entity.dart';

/// Page du plan de soins
/// 
/// Affiche et permet de partager le plan de soins
class PlanSoinsPage extends StatelessWidget {
  const PlanSoinsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan de soins'),
        actions: [
          IconButton(
            onPressed: () => _partagerPlan(context),
            icon: const Icon(Icons.share),
          ),
          IconButton(
            onPressed: () => _telechargerPDF(context),
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Card(
              color: AppColors.vertClair,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.vert,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.description,
                        color: AppColors.fondBlanc,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Plan de soins',
                            style: AppTextStyles.h3(color: AppColors.vert),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Consultation du 15 mai 2024',
                            style: AppTextStyles.corps(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Motif de consultation
            _buildSection(
              'Motif de consultation',
              'Fièvre persistante et maux de tête depuis 3 jours',
            ),

            const SizedBox(height: 16),

            // Diagnostic provisoire
            _buildSection(
              'Diagnostic provisoire',
              'Paludisme simple (suspicion)',
            ),

            const SizedBox(height: 16),

            // Médicaments prescrits
            _buildMedicamentsSection(),

            const SizedBox(height: 16),

            // Conseils hygiéno-diététiques
            _buildSection(
              'Conseils hygiéno-diététiques',
              '• Repos au lit\n'
              '• Hydratation abondante\n'
              '• Alimentation légère\n'
              '• Éviter les efforts physiques',
            ),

            const SizedBox(height: 16),

            // Prochain rendez-vous
            _buildSection(
              'Prochain rendez-vous',
              '22 mai 2024 à 09:00\n'
              'Centre de Santé de Mvog Ada',
            ),

            const SizedBox(height: 16),

            // Signaux d'alarme
            _buildAlerteSection(),

            const SizedBox(height: 32),

            // Signature du médecin
            Center(
              child: Column(
                children: [
                  Text(
                    'Dr. Nkodo Jean',
                    style: AppTextStyles.corpsGras(),
                  ),
                  Text(
                    'Médecin généraliste',
                    style: AppTextStyles.legende(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Inscrit au conseil de l\'Ordre des Médecins',
                    style: AppTextStyles.legende(
                      color: AppColors.texteDesactive,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _partagerPlan(context),
                    icon: const Icon(Icons.share),
                    label: const Text('Partager'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _telechargerPDF(context),
                    icon: const Icon(Icons.download),
                    label: const Text('Télécharger PDF'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String titre, String contenu) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre, style: AppTextStyles.h3()),
            const SizedBox(height: 8),
            Text(contenu, style: AppTextStyles.corps()),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicamentsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Médicaments prescrits', style: AppTextStyles.h3()),
            const SizedBox(height: 12),
            _buildMedicamentItem(
              'Artemether-Lumefantrine',
              '1 comprimé',
              '2 fois par jour',
              '3 jours',
            ),
            const Divider(),
            _buildMedicamentItem(
              'Paracétamol',
              '500mg',
              '3 fois par jour',
              '5 jours',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicamentItem(
    String nom,
    String dosage,
    String frequence,
    String duree,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.vertClair,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.medication,
              color: AppColors.vert,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nom, style: AppTextStyles.corpsGras()),
                const SizedBox(height: 2),
                Text(
                  '$dosage • $frequence • $duree',
                  style: AppTextStyles.legende(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlerteSection() {
    return Card(
      color: AppColors.rougeClair,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning, color: AppColors.rouge),
                const SizedBox(width: 8),
                Text(
                  'Signaux d\'alarme',
                  style: AppTextStyles.h3(color: AppColors.rouge),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Consultez immédiatement un médecin si vous observez :\n'
              '• Difficultés respiratoires\n'
              '• Confusion mentale\n'
              '• Convulsions\n'
              '• Saignements anormaux',
              style: AppTextStyles.corps(),
            ),
          ],
        ),
      ),
    );
  }

  void _partagerPlan(BuildContext context) {
    // TODO: Partager via WhatsApp, SMS, Email
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Partage en cours...')),
    );
  }

  void _telechargerPDF(BuildContext context) async {
    final profilState = context.read<ProfilBloc>().state;
    final profil = profilState is ProfilSuccess ? profilState.profil : null;

    if (profil == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez d\'abord charger votre profil')),
      );
      return;
    }

    final medications = [
      {'nom': 'Coartem', 'dosage': '20/120mg', 'frequence': '2 cp x 2/j', 'duree': '3 jours'},
      {'nom': 'Paracétamol', 'dosage': '500mg', 'frequence': '2 cp x 3/j', 'duree': '5 jours'},
    ];

    final conseils = [
      'Repos au lit',
      'Hydratation abondante',
      'Dormir sous moustiquaire imprégnée',
      'Revenir si la fièvre persiste après 48h',
    ];

    try {
      await getIt<PDFService>().generateCarePlanPDF(
        profil: profil,
        medications: medications,
        conseils: conseils,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la génération du PDF: $e')),
      );
    }
  }
}
