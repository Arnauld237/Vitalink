import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Card d'un établissement de santé
/// 
/// Affiche :
/// - Badge type (H/D/Rx)
/// - Distance
/// - Statut ouvert/fermé
/// - Boutons d'appel et d'itinéraire
class CarteStructure extends StatelessWidget {
  final String nom;
  final TypeStructure type;
  final String? adresse;
  final double? distance; // en km
  final bool estOuvert;
  final String? horaires;
  final String? telephone;
  final List<String>? services;
  final bool gardeNuit;
  final VoidCallback? onTap;

  const CarteStructure({
    super.key,
    required this.nom,
    required this.type,
    this.adresse,
    this.distance,
    this.estOuvert = false,
    this.horaires,
    this.telephone,
    this.services,
    this.gardeNuit = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header avec badge type et distance
              Row(
                children: [
                  // Badge type
                  _buildTypeBadge(),
                  const SizedBox(width: 8),
                  
                  // Badge garde de nuit
                  if (gardeNuit) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.violetClair,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.nights_stay,
                            size: 12,
                            color: AppColors.violet,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'GARDE',
                            style: TextStyle(
                              color: AppColors.violet,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  
                  const Spacer(),
                  
                  // Distance
                  if (distance != null) ...[
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color: AppColors.texteDesactive,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${distance!.toStringAsFixed(1)} km',
                      style: AppTextStyles.legende(),
                    ),
                  ],
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Nom
              Text(
                nom,
                style: AppTextStyles.titreCard(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Adresse
              if (adresse != null) ...[
                Text(
                  adresse!,
                  style: AppTextStyles.legende(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              
              const SizedBox(height: 8),
              
              // Statut ouvert/fermé
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: estOuvert ? AppColors.vert : AppColors.rouge,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    estOuvert ? 'Ouvert' : 'Fermé',
                    style: AppTextStyles.legende(
                      color: estOuvert ? AppColors.vert : AppColors.rouge,
                    ),
                  ),
                  if (horaires != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      '• $horaires',
                      style: AppTextStyles.legende(
                        color: AppColors.texteDesactive,
                      ),
                    ),
                  ],
                ],
              ),
              
              // Services
              if (services != null && services!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: services!
                      .take(3)
                      .map((service) => Chip(
                            label: Text(
                              service,
                              style: const TextStyle(fontSize: 11),
                            ),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ))
                      .toList(),
                ),
              ],
              
              const SizedBox(height: 12),
              
              // Boutons d'action
              Row(
                children: [
                  // Bouton appeler
                  if (telephone != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _appeler(telephone!),
                        icon: const Icon(Icons.phone, size: 18),
                        label: const Text('Appeler'),
                      ),
                    )
                  else
                    const Spacer(),
                  
                  const SizedBox(width: 8),
                  
                  // Bouton itinéraire
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _ouvrirItineraire(),
                      icon: const Icon(Icons.directions, size: 18),
                      label: const Text('Itinéraire'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeBadge() {
    Color backgroundColor;
    Color foregroundColor;
    String label;
    IconData icon;

    switch (type) {
      case TypeStructure.hopital:
        backgroundColor = AppColors.rougeClair;
        foregroundColor = AppColors.rouge;
        label = 'H';
        icon = Icons.local_hospital;
        break;
      case TypeStructure.dispensaire:
        backgroundColor = AppColors.bleuClair;
        foregroundColor = AppColors.bleu;
        label = 'D';
        icon = Icons.medical_services;
        break;
      case TypeStructure.pharmacie:
        backgroundColor = AppColors.vertClair;
        foregroundColor = AppColors.vert;
        label = 'Rx';
        icon = Icons.local_pharmacy;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: foregroundColor,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _appeler(String numero) async {
    final uri = Uri.parse('tel:$numero');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _ouvrirItineraire() async {
    // TODO: Ouvrir l'application de cartes avec l'itinéraire
    // Utiliser OSRM ou Google Maps
  }
}

/// Types de structures sanitaires
enum TypeStructure {
  hopital,
  dispensaire,
  pharmacie,
}
