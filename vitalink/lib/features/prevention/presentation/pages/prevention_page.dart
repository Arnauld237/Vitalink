import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/widgets/bouton_tts.dart';

/// Page de prévention et alertes épidémiques
///
/// Affiche :
/// - Alertes épidémiques
/// - Rappels de vaccins
/// - Conseils de prévention
class PreventionPage extends StatelessWidget {
  const PreventionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prévention'),
        actions: [
          // Bouton TTS global pour lire toute la page
          Builder(
            builder: (context) {
              final tts = getIt<TTSService>();
              return IconButton(
                icon: const Icon(Icons.volume_up_rounded),
                tooltip: 'Écouter la page',
                onPressed: () => _speakAllPrevention(tts),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Alerte épidémique
            _buildAlerteCard(),

            const SizedBox(height: 24),

            // Rappels de vaccins
            _buildVaccinsSection(),

            const SizedBox(height: 24),

            // Conseils de prévention
            _buildConseilsSection(),

            const SizedBox(height: 24),

            // Calendrier saisonnier
            _buildCalendrierSection(),
          ],
        ),
      ),
    );
  }

  /// Lit toute la page de prévention à voix haute
  void _speakAllPrevention(TTSService tts) {
    final buffer = StringBuffer();
    buffer.write('Page de prévention. ');

    buffer.write('Alerte épidémique: ');
    buffer.write(
      'Augmentation des cas de paludisme dans la région du Centre. ',
    );
    buffer.write(
      'Prenez vos précautions: moustiquaires, répulsifs, ',
    );
    buffer.write('consultation en cas de fièvre. ');

    buffer.write('Rappels de vaccins: ');
    buffer.write(
      'Fièvre jaune à renouveler dans 6 mois. ',
    );
    buffer.write('Hépatite B à jour. ');
    buffer.write('Méningite: campagne en cours. ');

    buffer.write('Conseils: ');
    buffer.write(
      'Paludisme: utilisez une moustiquaire imprégnée. ',
    );
    buffer.write(
      'Hygiène: lavez-vous les mains régulièrement. ',
    );
    buffer.write('Eau: buvez de l\'eau potable ou bouillie. ');

    buffer.write('Calendrier saisonnier: ');
    buffer.write(
      'Saison des pluies de mars à juin, risque élevé de paludisme. ',
    );
    buffer.write(
      'Saison sèche d\'octobre à mars, risque de méningite.',
    );

    tts.speak(buffer.toString());
  }

  Widget _buildAlerteCard() {
    final tts = getIt<TTSService>();
    final alertTitle = 'Alerte épidémique';
    final alertMessage =
        'Augmentation des cas de paludisme dans la région du Centre. '
        'Prenez vos précautions : moustiquaires, répulsifs, '
        'consultation en cas de fièvre.';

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
                Expanded(
                  child: Text(
                    alertTitle,
                    style: AppTextStyles.h3(color: AppColors.rouge),
                  ),
                ),
                BoutonTTSInline(
                  text: '$alertTitle. $alertMessage',
                  ttsService: tts,
                  color: AppColors.rouge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(alertMessage, style: AppTextStyles.corps()),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {},
              child: const Text('En savoir plus'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccinsSection() {
    final tts = getIt<TTSService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Rappels de vaccins', style: AppTextStyles.h3()),
            const Spacer(),
            BoutonTTSInline(
              text:
                  'Rappels de vaccins: '
                  'Fièvre jaune à renouveler dans 6 mois. '
                  'Hépatite B à jour. '
                  'Méningite: campagne en cours.',
              ttsService: tts,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              _buildVaccinItem(
                'Vaccin contre la fièvre jaune',
                'À renouveler dans 6 mois',
                Icons.vaccines,
                AppColors.ambre,
              ),
              const Divider(height: 1),
              _buildVaccinItem(
                'Vaccin contre l\'hépatite B',
                'À jour',
                Icons.check_circle,
                AppColors.vert,
              ),
              const Divider(height: 1),
              _buildVaccinItem(
                'Vaccin contre la méningite',
                'Campagne en cours',
                Icons.campaign,
                AppColors.bleu,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVaccinItem(
    String nom,
    String statut,
    IconData icon,
    Color color,
  ) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(nom, style: AppTextStyles.corpsGras()),
      subtitle: Text(statut, style: AppTextStyles.legende(color: color)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BoutonTTSInline(
            text: '$nom: $statut',
            ttsService: getIt<TTSService>(),
            color: color,
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  Widget _buildConseilsSection() {
    final tts = getIt<TTSService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Conseils de prévention', style: AppTextStyles.h3()),
            const Spacer(),
            BoutonTTSInline(
              text:
                  'Conseils de prévention: '
                  'Paludisme, utilisez une moustiquaire imprégnée. '
                  'Hygiène, lavez-vous les mains régulièrement. '
                  'Eau, buvez de l\'eau potable ou bouillie.',
              ttsService: tts,
            ),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildConseilCard(
                'Paludisme',
                'Utilisez une moustiquaire imprégnée',
                Icons.bed,
                AppColors.bleu,
              ),
              const SizedBox(width: 12),
              _buildConseilCard(
                'Hygiène',
                'Lavez-vous les mains régulièrement',
                Icons.wash,
                AppColors.vert,
              ),
              const SizedBox(width: 12),
              _buildConseilCard(
                'Eau',
                'Buvez de l\'eau potable ou bouillie',
                Icons.water_drop,
                AppColors.violet,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConseilCard(
    String titre,
    String conseil,
    IconData icon,
    Color color,
  ) {
    final tts = getIt<TTSService>();

    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 32),
              const Spacer(),
              BoutonTTSInline(
                text: '$titre: $conseil',
                ttsService: tts,
                color: color,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(titre, style: AppTextStyles.titreCard(color: color)),
          const SizedBox(height: 4),
          Text(conseil, style: AppTextStyles.corps()),
        ],
      ),
    );
  }

  Widget _buildCalendrierSection() {
    final tts = getIt<TTSService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Calendrier saisonnier', style: AppTextStyles.h3()),
            const Spacer(),
            BoutonTTSInline(
              text:
                  'Calendrier saisonnier: '
                  'Saison des pluies de mars à juin, risque élevé de paludisme. '
                  'Saison sèche d\'octobre à mars, risque de méningite.',
              ttsService: tts,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSaisonItem(
                  'Saison des pluies (Mars - Juin)',
                  'Risque élevé de paludisme',
                  Icons.water,
                  AppColors.bleu,
                ),
                const SizedBox(height: 12),
                _buildSaisonItem(
                  'Saison sèche (Octobre - Mars)',
                  'Risque de méningite',
                  Icons.wb_sunny,
                  AppColors.ambre,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaisonItem(
    String saison,
    String risque,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(saison, style: AppTextStyles.corpsGras()),
              const SizedBox(height: 2),
              Text(risque, style: AppTextStyles.legende()),
            ],
          ),
        ),
        BoutonTTSInline(
          text: '$saison: $risque',
          ttsService: getIt<TTSService>(),
          color: color,
        ),
      ],
    );
  }
}
