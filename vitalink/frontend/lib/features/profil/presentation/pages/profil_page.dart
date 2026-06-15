import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:vitalink/features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/widgets/pass_sante_widget.dart';
import '../../domain/entities/profil_entity.dart';
import '../bloc/profil_bloc.dart';

/// Page de profil médical
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon Profil'),
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Ouvrir les paramètres
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: BlocBuilder<ProfilBloc, ProfilState>(
        builder: (context, state) {
          if (state is ProfilLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ProfilError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.rouge),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProfilBloc>().add(const ProfilLoaded());
                    },
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final profil = state is ProfilSuccess ? state.profil : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header avec photo et nom
                _buildHeader(profil),
                
                const SizedBox(height: 24),
                
                // Pass Santé QR
                _buildPassSanteSection(context, profil),
                
                const SizedBox(height: 24),
                
                // Informations médicales
                _buildInfoMedicaleSection(profil),
                
                const SizedBox(height: 24),
                
                // Contact d'urgence
                _buildContactUrgenceSection(profil),
                
                const SizedBox(height: 24),
                
                // Pathologies chroniques
                _buildPathologiesSection(profil),
                
                const SizedBox(height: 32),
                
                // Bouton modifier
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Naviguer vers la page d'édition
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Modifier mon profil'),
                ),
                
                const SizedBox(height: 16),
                
                // Bouton déconnexion
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<AuthBloc>().add(const AuthSignedOut());
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Déconnexion'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.rouge,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(ProfilEntity? profil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Photo de profil
            CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.bleuClair,
              backgroundImage: profil?.photoUrl != null
                  ? NetworkImage(profil!.photoUrl!)
                  : null,
              child: profil?.photoUrl == null
                  ? const Icon(Icons.person, size: 40, color: AppColors.bleu)
                  : null,
            ),
            const SizedBox(width: 16),
            
            // Nom et infos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profil?.nomComplet ?? 'Utilisateur',
                    style: AppTextStyles.h2(),
                  ),
                  if (profil?.age != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${profil!.age} ans • ${profil.sexe == 'M' ? 'Homme' : profil.sexe == 'F' ? 'Femme' : ''}',
                      style: AppTextStyles.corps(color: AppColors.texteSecondaire),
                    ),
                  ],
                  if (profil?.groupeSanguin != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.rougeClair,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Groupe sanguin: ${profil!.groupeSanguin}',
                        style: AppTextStyles.legende(color: AppColors.rouge),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPassSanteSection(BuildContext context, ProfilEntity? profil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.qr_code, color: AppColors.bleu),
                const SizedBox(width: 8),
                Text('Pass Santé', style: AppTextStyles.h3()),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Scannez ce code en cas d\'urgence pour accéder à vos informations médicales vitales.',
              style: AppTextStyles.corps(color: AppColors.texteSecondaire),
            ),
            const SizedBox(height: 16),
            Center(
              child: PassSanteWidget(
                qrData: _generateQRData(profil),
                derniereMiseAJour: profil?.updatedAt,
                size: 180,
                onTap: () => context.push('/pass-sante'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoMedicaleSection(ProfilEntity? profil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.medical_information, color: AppColors.vert),
                const SizedBox(width: 8),
                Text('Informations médicales', style: AppTextStyles.h3()),
              ],
            ),
            const SizedBox(height: 16),
            
            // Allergies
            _buildInfoItem(
              'Allergies médicamenteuses',
              profil?.allergiesMedicamenteuses.isEmpty ?? true
                  ? 'Aucune connue'
                  : profil!.allergiesMedicamenteuses.join(', '),
              isAlert: profil?.allergiesMedicamenteuses.isNotEmpty ?? false,
            ),
            
            _buildInfoItem(
              'Allergies alimentaires',
              profil?.allergiesAlimentaires.isEmpty ?? true
                  ? 'Aucune connue'
                  : profil!.allergiesAlimentaires.join(', '),
            ),
            
            _buildInfoItem(
              'Antécédents médicaux',
              profil?.antecedentsMedicaux.isEmpty ?? true
                  ? 'Aucun'
                  : profil!.antecedentsMedicaux.join(', '),
            ),
            
            _buildInfoItem(
              'Traitements en cours',
              profil?.traitementsEnCours.isEmpty ?? true
                  ? 'Aucun'
                  : profil!.traitementsEnCours.map((t) => t.nom).join(', '),
            ),
            
            if (profil?.medecinTraitant != null) ...[
              const Divider(),
              _buildInfoItem(
                'Médecin traitant',
                '${profil!.medecinTraitant}${profil.medecinTraitantTelephone != null ? '\n${profil.medecinTraitantTelephone}' : ''}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContactUrgenceSection(ProfilEntity? profil) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.contact_phone, color: AppColors.ambre),
                const SizedBox(width: 8),
                Text('Contact d\'urgence', style: AppTextStyles.h3()),
              ],
            ),
            const SizedBox(height: 16),
            
            if (profil?.contactUrgenceNom != null) ...[
              _buildInfoItem('Nom', profil!.contactUrgenceNom!),
              if (profil.contactUrgenceTelephone != null)
                _buildInfoItem('Téléphone', profil.contactUrgenceTelephone!),
              if (profil.contactUrgenceRelation != null)
                _buildInfoItem('Relation', profil.contactUrgenceRelation!),
            ] else ...[
              Text(
                'Aucun contact d\'urgence renseigné',
                style: AppTextStyles.corps(color: AppColors.texteSecondaire),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPathologiesSection(ProfilEntity? profil) {
    final pathologies = <String>[];
    if (profil?.hasDiabete ?? false) pathologies.add('Diabète');
    if (profil?.hasHypertension ?? false) pathologies.add('Hypertension');
    if (profil?.hasVIH ?? false) pathologies.add('VIH');
    if (profil?.hasTuberculose ?? false) pathologies.add('Tuberculose');
    if (profil?.hasAsthme ?? false) pathologies.add('Asthme');
    if (profil?.hasEpilepsie ?? false) pathologies.add('Épilepsie');
    pathologies.addAll(profil?.autresPathologies ?? []);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.healing, color: AppColors.violet),
                const SizedBox(width: 8),
                Text('Pathologies chroniques', style: AppTextStyles.h3()),
              ],
            ),
            const SizedBox(height: 16),
            
            if (pathologies.isEmpty) ...[
              Text(
                'Aucune pathologie chronique déclarée',
                style: AppTextStyles.corps(color: AppColors.texteSecondaire),
              ),
            ] else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: pathologies.map((p) => Chip(
                  label: Text(p),
                  backgroundColor: AppColors.violetClair,
                  labelStyle: AppTextStyles.corps(color: AppColors.violet),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {bool isAlert = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.label(),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: AppTextStyles.corpsGras(
                color: isAlert ? AppColors.rouge : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _generateQRData(ProfilEntity? profil) {
    // TODO: Générer le HTML encodé en Base64 pour le QR Code
    return 'VITALINK:${profil?.id ?? 'demo'}';
  }
}
