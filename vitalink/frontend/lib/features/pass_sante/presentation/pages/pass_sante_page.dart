import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/pdf_service.dart';
import '../../../../core/widgets/pass_sante_widget.dart';
import '../../../profil/presentation/bloc/profil_bloc.dart';

/// Page du Pass Santé
/// 
/// Affiche le QR Code du Pass Santé en plein écran
/// Permet l'export et le partage
class PassSantePage extends StatelessWidget {
  const PassSantePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pass Santé'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'share':
                  _partager(context);
                  break;
                case 'print':
                  _imprimer(context);
                  break;
                case 'export':
                  _exporter(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 8),
                    Text('Partager'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'print',
                child: Row(
                  children: [
                    Icon(Icons.print),
                    SizedBox(width: 8),
                    Text('Imprimer'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Exporter'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Information
            Card(
              color: AppColors.bleuClair,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.bleu),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Ce QR Code contient vos informations médicales vitales. '
                        'Il peut être scanné par n\'importe quel smartphone.',
                        style: AppTextStyles.corps(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // QR Code
            PassSanteWidget(
              qrData: 'VITALINK:DEMO',
              derniereMiseAJour: DateTime.now(),
              size: 280,
            ),

            const SizedBox(height: 32),

            // Actions
            _buildActionsSection(context),

            const SizedBox(height: 32),

            // Confidentialité
            _buildConfidentialitySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Actions', style: AppTextStyles.h3()),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                'Autocollant',
                Icons.sticky_note_2,
                AppColors.ambre,
                () => _exporterAutocollant(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                'Carte',
                Icons.credit_card,
                AppColors.vert,
                () => _exporterCarte(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTextStyles.corpsGras(color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidentialitySection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ambreClair,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.privacy_tip, color: AppColors.ambre),
              const SizedBox(width: 8),
              Text(
                'Confidentialité',
                style: AppTextStyles.h3(color: AppColors.ambre),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Ce QR Code contient des données médicales sensibles. '
            'Ne le partagez qu\'avec des personnes de confiance (famille, médecins, secouristes). '
            'Vos données ne sont jamais stockées sur nos serveurs.',
            style: AppTextStyles.corps(),
          ),
        ],
      ),
    );
  }

  void _partager(BuildContext context) {
    Share.share(
      'Voici mon Pass Santé VitaLink. '
      'Scannez ce QR Code pour accéder à mes informations médicales vitales en cas d\'urgence.',
      subject: 'Pass Santé VitaLink',
    );
  }

  void _imprimer(BuildContext context) {
    _exporterCarte(context);
  }

  void _exporter(BuildContext context) {
    _exporterCarte(context);
  }

  void _exporterAutocollant(BuildContext context) {
    // TODO: Exporter en format autocollant (400x400px)
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export autocollant en cours...')),
    );
  }

  void _exporterCarte(BuildContext context) async {
    final profilState = context.read<ProfilBloc>().state;
    if (profilState is! ProfilSuccess || profilState.profil == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil non chargé')),
      );
      return;
    }

    final profil = profilState.profil!;
    final qrData = 'VITALINK:PASS:${profil.id}:${profil.nom}:${profil.prenom}:${profil.groupeSanguin}';

    try {
      await getIt<PDFService>().generatePassSantePDF(
        profil: profil,
        qrData: qrData,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }
}
