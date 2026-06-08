import 'dart:math';

import 'package:flutter/material.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

/// Page de téléconsultation avec Jitsi Meet intégré
class TeleconsultationPage extends StatefulWidget {
  const TeleconsultationPage({super.key});

  @override
  State<TeleconsultationPage> createState() => _TeleconsultationPageState();
}

class _TeleconsultationPageState extends State<TeleconsultationPage> {
  final JitsiMeet _jitsiMeet = JitsiMeet();
  bool _isInCall = false;
  String? _currentRoom;
  final String _patientName = 'Patient';
  final List<Map<String, String>> _historique = [];

  @override
  void dispose() {
    _jitsiMeet.hangUp();
    super.dispose();
  }

  /// Génère un nom de salle unique
  String _genererRoomName() {
    final random = Random().nextInt(99999);
    final dateStr = DateTime.now().millisecondsSinceEpoch.toString();
    return 'vitalink-consult-${dateStr.substring(dateStr.length - 6)}-$random';
  }

  /// Formate une date courte
  String _formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year} ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  /// Lance une consultation Jitsi Meet
  Future<void> _demarrerConsultation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.video_call, color: AppColors.violet),
            SizedBox(width: 12),
            Text('Démarrer consultation'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'La consultation vidéo va démarrer. '
              'Assurez-vous d\'avoir :',
            ),
            const SizedBox(height: 16),
            _buildCheckItem(Icons.wifi, 'Une bonne connexion internet'),
            const SizedBox(height: 8),
            _buildCheckItem(Icons.mic, 'Un microphone fonctionnel'),
            const SizedBox(height: 8),
            _buildCheckItem(Icons.videocam, 'Une caméra disponible'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.violetClair,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.violet, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Consultation sécurisée via Jitsi Meet',
                      style: AppTextStyles.legende(color: AppColors.violet),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(ctx).pop(true),
            icon: const Icon(Icons.call),
            label: const Text('Démarrer'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vert,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final roomName = _genererRoomName();
    _currentRoom = roomName;

    try {
      final options = JitsiMeetConferenceOptions(
        serverURL: ApiEndpoints.jitsiMeetBaseUrl,
        room: roomName,
        userInfo: JitsiMeetUserInfo(
          displayName: _patientName,
          email: 'patient@vitalink.cm',
        ),
        configOverrides: {
          'prejoinpage.enabled': false,
          'startWithAudioMuted': false,
          'startWithVideoMuted': false,
        },
        featureFlags: {
          'prejoinpage.enabled': false,
          'pip.enabled': true,
          'calendar.enabled': false,
          'chat.enabled': true,
          'raise-hand.enabled': false,
          'recording.enabled': false,
          'live-streaming.enabled': false,
          'toolbox.alwaysVisible': true,
        },
      );

      setState(() => _isInCall = true);
      await _jitsiMeet.join(
        options,
        JitsiMeetEventListener(
          conferenceJoined: (url) {
            debugPrint('[Jitsi] Conférence rejointe: $url');
          },
          conferenceTerminated: (url, error) {
            debugPrint('[Jitsi] Conférence terminée: $url, erreur: $error');
            if (mounted) {
              setState(() {
                _isInCall = false;
                if (_currentRoom != null) {
                  _historique.insert(0, {
                    'medecin': 'Consultation vidéo',
                    'date': _formaterDate(DateTime.now()),
                    'room': _currentRoom!,
                  });
                  // Limiter l'historique à 20 entrées
                  if (_historique.length > 20) {
                    _historique.removeLast();
                  }
                }
                _currentRoom = null;
              });
            }
          },
          participantJoined: (email, name, role, participantId) {
            debugPrint('[Jitsi] Participant rejoint: $name ($participantId)');
          },
          participantLeft: (participantId) {
            debugPrint('[Jitsi] Participant parti: $participantId');
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isInCall = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de connexion: $e'),
            backgroundColor: AppColors.rouge,
          ),
        );
      }
    }
  }

  Widget _buildCheckItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.vert, size: 20),
        const SizedBox(width: 12),
        Text(text, style: AppTextStyles.corps()),
      ],
    );
  }

  /// Partage le lien de la salle
  Future<void> _partagerLien(String room) async {
    final uri = Uri.parse('${ApiEndpoints.jitsiMeetBaseUrl}/$room');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Rejoindre une salle depuis l'historique
  Future<void> _rejoindreSalle(String room) async {
    try {
      final options = JitsiMeetConferenceOptions(
        serverURL: ApiEndpoints.jitsiMeetBaseUrl,
        room: room,
        userInfo: JitsiMeetUserInfo(displayName: _patientName),
        configOverrides: {'prejoinpage.enabled': false},
        featureFlags: {
          'prejoinpage.enabled': false,
          'pip.enabled': true,
          'recording.enabled': false,
          'live-streaming.enabled': false,
        },
      );
      await _jitsiMeet.join(options);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.rouge,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Téléconsultation'),
        actions: [
          if (_isInCall)
            IconButton(
              icon: const Icon(Icons.call_end, color: AppColors.rouge),
              tooltip: 'Terminer l\'appel',
              onPressed: () {
                _jitsiMeet.hangUp();
                setState(() => _isInCall = false);
              },
            ),
        ],
      ),
      body: _isInCall ? _buildInCallUI() : _buildMainUI(),
    );
  }

  /// UI quand un appel est en cours
  Widget _buildInCallUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Indicateur d'appel
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.vert.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.videocam,
                size: 48,
                color: AppColors.vert,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Consultation en cours',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Salle: $_currentRoom',
              style: AppTextStyles.corps(color: AppColors.texteSecondaire),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Bouton partager
            OutlinedButton.icon(
              onPressed: () => _partagerLien(_currentRoom ?? ''),
              icon: const Icon(Icons.share),
              label: const Text('Partager le lien'),
            ),
            const SizedBox(height: 48),
            // Bouton terminer
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  _jitsiMeet.hangUp();
                  setState(() => _isInCall = false);
                },
                icon: const Icon(Icons.call_end),
                label: const Text(
                  'Terminer la consultation',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.rouge,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// UI principale de la page
  Widget _buildMainUI() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Card(
            color: AppColors.violetClair,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.violet,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.video_call,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Consultation vidéo',
                          style: AppTextStyles.h3(color: AppColors.violet),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Parlez avec un médecin en visioconférence sécurisée',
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

          // Médecins disponibles
          Text('Médecins disponibles', style: AppTextStyles.h3()),
          const SizedBox(height: 12),

          _buildMedecinCard(
            'Dr. Nkodo',
            'Médecin généraliste',
            'Disponible maintenant',
            AppColors.vert,
            'dr-nkodo',
          ),
          const SizedBox(height: 8),
          _buildMedecinCard(
            'Dr. Mballa',
            'Cardiologue',
            'Prochain créneau: 14:00',
            AppColors.ambre,
            'dr-mballa',
          ),
          const SizedBox(height: 8),
          _buildMedecinCard(
            'Dr. Fouda',
            'Pédiatre',
            'Disponible maintenant',
            AppColors.vert,
            'dr-fouda',
          ),

          const SizedBox(height: 24),

          // Informations
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bleuClair,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lock, color: AppColors.bleu, size: 18),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Consultations 100% chiffrées de bout en bout via Jitsi Meet',
                    style: AppTextStyles.legende(color: AppColors.bleu),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Bouton principal
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _demarrerConsultation(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.violet,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.video_call),
              label: const Text(
                'Démarrer une consultation',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Historique
          if (_historique.isNotEmpty) ...[
            Text('Historique des consultations', style: AppTextStyles.h3()),
            const SizedBox(height: 12),
            ..._historique.map((item) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.videocam, color: AppColors.violet),
                    title: Text(
                      item['medecin'] ?? 'Consultation',
                      style: AppTextStyles.corpsGras(),
                    ),
                    subtitle: Text(
                      item['date'] ?? '',
                      style: AppTextStyles.legende(),
                    ),
                    trailing: TextButton.icon(
                      onPressed: () => _rejoindreSalle(item['room'] ?? ''),
                      icon: const Icon(Icons.replay, size: 18),
                      label: const Text('Rejoindre'),
                    ),
                  ),
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildMedecinCard(
    String nom,
    String specialite,
    String disponibilite,
    Color statusColor,
    String roomSuffix,
  ) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.violetClair,
          child: Text(
            nom.substring(4, 6),
            style: AppTextStyles.corpsGras(color: AppColors.violet),
          ),
        ),
        title: Text(nom, style: AppTextStyles.corpsGras()),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(specialite, style: AppTextStyles.legende()),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  disponibilite,
                  style: AppTextStyles.legende(color: statusColor),
                ),
              ],
            ),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () {
            // Appel direct au médecin via Jitsi
            final room = 'vitalink-$roomSuffix-${DateTime.now().millisecondsSinceEpoch}';
            _rejoindreSalle(room);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.violet,
            foregroundColor: Colors.white,
          ),
          child: const Text('Appeler'),
        ),
      ),
    );
  }
}
