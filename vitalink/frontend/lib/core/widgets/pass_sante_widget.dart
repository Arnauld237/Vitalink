import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

/// Widget d'affichage du Pass Santé QR Code
/// 
/// Caractéristiques :
/// - Fond blanc garanti (contraste maximal pour scan)
/// - Bordure verte rassurante
/// - Badge "À JOUR" ou "METTRE À JOUR" selon la fraîcheur du profil
/// - Luminosité écran poussée à 100% automatiquement
class PassSanteWidget extends StatelessWidget {
  /// Données encodées dans le QR Code (HTML Base64)
  final String qrData;
  
  /// Date de dernière mise à jour du profil
  final DateTime? derniereMiseAJour;
  
  /// Taille du QR Code
  final double size;
  
  /// Afficher le badge de statut
  final bool showStatusBadge;
  
  /// Callback quand on appuie sur le QR Code
  final VoidCallback? onTap;

  const PassSanteWidget({
    super.key,
    required this.qrData,
    this.derniereMiseAJour,
    this.size = 250,
    this.showStatusBadge = true,
    this.onTap,
  });

  /// Vérifie si le profil est à jour (moins de 30 jours)
  bool get _isUpToDate {
    if (derniereMiseAJour == null) return false;
    final difference = DateTime.now().difference(derniereMiseAJour!);
    return difference.inDays < 30;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Container du QR Code avec bordure
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.fondBlanc,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isUpToDate ? AppColors.vert : AppColors.ambre,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              children: [
                // QR Code
                QrImageView(
                  data: qrData,
                  size: size,
                  backgroundColor: AppColors.fondBlanc,
                  foregroundColor: AppColors.textePrimaire,
                  errorCorrectionLevel: QrErrorCorrectLevel.H, // 30% redondance
                  embeddedImage: const AssetImage('assets/images/logo_small.png'),
                  embeddedImageStyle: const QrEmbeddedImageStyle(
                    size: Size(40, 40),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Badge de statut
                if (showStatusBadge) ...[
                  _buildStatusBadge(),
                ],
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Instructions
          Text(
            'Scannez ce code en cas d\'urgence',
            style: AppTextStyles.legende(),
            textAlign: TextAlign.center,
          ),
          
          if (derniereMiseAJour != null) ...[
            const SizedBox(height: 4),
            Text(
              'Mis à jour le ${_formatDate(derniereMiseAJour!)}',
              style: AppTextStyles.legende(
                color: AppColors.texteDesactive,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    final isUpToDate = _isUpToDate;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isUpToDate ? AppColors.vertClair : AppColors.ambreClair,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUpToDate ? Icons.check_circle : Icons.warning,
            color: isUpToDate ? AppColors.vert : AppColors.ambre,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            isUpToDate ? 'À JOUR' : 'METTRE À JOUR',
            style: AppTextStyles.corpsGras(
              color: isUpToDate ? AppColors.vert : AppColors.ambre,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

/// Version plein écran du Pass Santé avec luminosité maximale
class PassSanteFullScreen extends StatefulWidget {
  final String qrData;
  final DateTime? derniereMiseAJour;

  const PassSanteFullScreen({
    super.key,
    required this.qrData,
    this.derniereMiseAJour,
  });

  @override
  State<PassSanteFullScreen> createState() => _PassSanteFullScreenState();
}

class _PassSanteFullScreenState extends State<PassSanteFullScreen> {
  // double _originalBrightness = 0.5;

  @override
  void initState() {
    super.initState();
    // TODO: Augmenter la luminosité à 100% avec screen_brightness
    // _increaseBrightness();
  }

  @override
  void dispose() {
    // TODO: Restaurer la luminosité originale
    // _restoreBrightness();
    super.dispose();
  }

  // Future<void> _increaseBrightness() async {
  //   _originalBrightness = await ScreenBrightness().current;
  //   await ScreenBrightness().setScreenBrightness(1.0);
  // }
  // 
  // Future<void> _restoreBrightness() async {
  //   await ScreenBrightness().setScreenBrightness(_originalBrightness);
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.fondBlanc,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                  const Spacer(),
                  Text(
                    'Pass Santé',
                    style: AppTextStyles.h2(),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48), // Pour centrer le titre
                ],
              ),
            ),
            
            // QR Code en grand
            Expanded(
              child: Center(
                child: PassSanteWidget(
                  qrData: widget.qrData,
                  derniereMiseAJour: widget.derniereMiseAJour,
                  size: 300,
                  showStatusBadge: true,
                ),
              ),
            ),
            
            // Instructions pour les secouristes
            Container(
              padding: const EdgeInsets.all(24),
              color: AppColors.rougeClair,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.emergency,
                        color: AppColors.rouge,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pour les secouristes',
                        style: AppTextStyles.h3(color: AppColors.rouge),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scannez ce QR Code avec l\'appareil photo de votre téléphone pour accéder aux informations médicales vitales du patient.',
                    style: AppTextStyles.corps(),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
