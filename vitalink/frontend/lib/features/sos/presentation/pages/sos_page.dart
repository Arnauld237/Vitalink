import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/geohash.dart';
import '../../../../core/widgets/pass_sante_widget.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../profil/presentation/bloc/profil_bloc.dart';
import '../bloc/sos_bloc.dart';
import '../../domain/entities/sos_alert.dart';
import '../../../../core/services/tts_service.dart';

class SOSPage extends StatelessWidget {
  const SOSPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SOSBloc>(
          create: (context) => getIt<SOSBloc>(),
        ),
        BlocProvider<ProfilBloc>(
          create: (context) => getIt<ProfilBloc>()..add(const ProfilLoaded()),
        ),
      ],
      child: const SOSView(),
    );
  }
}

class SOSView extends StatefulWidget {
  const SOSView({super.key});

  @override
  State<SOSView> createState() => _SOSViewState();
}

class _SOSViewState extends State<SOSView> with TickerProviderStateMixin {
  // État de l'UI
  bool _isPressed = false;
  int _countdown = 3;
  bool _emergencyActive = false;
  double _latitude = 0.0;
  double _longitude = 0.0;

  // Données patient (dynamiques)
  String _patientPrenom = '';
  String _patientGroupeSanguin = 'O+';
  List<String> _patientAllergies = [];
  String _patientTelephone = '';
  String _patientUserId = '';
  bool _patientConfigured = false;

  // Animations
  late AnimationController _pulseController;
  late AnimationController _countdownController;
  late AnimationController _sosButtonPulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Animation de pulsation permanente du bouton SOS
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    // Animation du compte à rebours (3s)
    _countdownController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _countdownController.addListener(() {
      final newCountdown = 3 - (_countdownController.value * 3).floor();
      if (newCountdown != _countdown && newCountdown >= 0) {
        setState(() => _countdown = newCountdown);
        HapticFeedback.mediumImpact();
      }
    });
    _countdownController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerEmergency();
      }
    });

    // Animation de battement cardiaque SOS
    _sosButtonPulseController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _sosButtonPulseController.repeat(reverse: true);
        _loadPatientData();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownController.dispose();
    _sosButtonPulseController.dispose();
    super.dispose();
  }

  /// Charge les données patient depuis AuthBloc + ProfilBloc
  void _loadPatientData() {
    // Récupérer l'ID et le nom depuis AuthBloc
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      final user = authState.user;
      _patientUserId = user.id;
      _patientPrenom = user.displayName ?? '';
      _patientTelephone = user.phoneNumber ?? '';
    }

    // Récupérer les données médicales depuis ProfilBloc
    final profilState = context.read<ProfilBloc>().state;
    if (profilState is ProfilSuccess) {
      final profil = profilState.profil;
      if (_patientPrenom.isEmpty) {
        _patientPrenom = profil?.prenom ?? '';
      }
      _patientGroupeSanguin = profil?.groupeSanguin ?? 'O+';
      _patientAllergies = [
        ...profil?.allergiesMedicamenteuses ?? [],
        ...profil?.allergiesAlimentaires ?? [],
      ];
      if (_patientTelephone.isEmpty) {
        _patientTelephone = profil?.contactUrgenceTelephone ?? '';
      }
    }

    // Configurer le SOSBloc avec les données réelles
    _configureSOSBloc();
  }

  /// Configure le SOSBloc avec les données patient réelles
  void _configureSOSBloc() {
    if (_patientConfigured) return;

    final bloc = context.read<SOSBloc>();
    bloc.configurePatient(
      userId: _patientUserId.isNotEmpty ? _patientUserId : 'anonymous',
      prenom: _patientPrenom.isNotEmpty ? _patientPrenom : 'Patient',
      groupeSanguin: _patientGroupeSanguin,
      allergies: _patientAllergies,
      telephone: _patientTelephone,
      roleSante: 'patient',
    );
    _patientConfigured = true;
  }

  // ===================================================================
  // Séquence SOS T=0 à T=60s
  // ===================================================================

  void _onSOSHoldStart() {
    setState(() {
      _isPressed = true;
      _countdown = 3;
    });
    _countdownController.forward(from: 0);
    HapticFeedback.lightImpact();
  }

  void _onSOSHoldCancel() {
    _countdownController.stop();
    _countdownController.reset();
    setState(() {
      _isPressed = false;
      _countdown = 3;
    });
  }

  Future<void> _triggerEmergency() async {
    HapticFeedback.heavyImpact();
    _countdownController.reset();
    setState(() {
      _isPressed = false;
      _countdown = 3;
      _emergencyActive = true;
    });

    // S'assurer que le patient est configuré
    _configureSOSBloc();

    // T=3s : Acquisition GPS
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _latitude = position.latitude;
      _longitude = position.longitude;
    } catch (e) {
      try {
        final lastPosition = await Geolocator.getLastKnownPosition();
        if (lastPosition != null) {
          _latitude = lastPosition.latitude;
          _longitude = lastPosition.longitude;
        }
      } catch (_) {
        _latitude = 3.8667;
        _longitude = 11.5167;
      }
    }

    final geohash = Geohash.encode(_latitude, _longitude);

    // Création de l'alerte avec les données réelles du patient
    final alert = SOSAlert(
      id: '',
      patientId: _patientUserId.isNotEmpty ? _patientUserId : 'anonymous',
      patientPrenom: _patientPrenom.isNotEmpty ? _patientPrenom : 'Patient',
      patientGroupeSanguin: _patientGroupeSanguin,
      patientAllergies: _patientAllergies,
      patientTraitements: const [],
      latitude: _latitude,
      longitude: _longitude,
      geohash: geohash,
      rayon: 50,
      statut: SOSStatus.actif,
      declencheA: DateTime.now(),
      repondants: const [],
    );

    context.read<SOSBloc>().add(SOSTriggered(alert));

    // Lire les infos d'urgence à voix haute
    final ttsService = getIt<TTSService>();
    await ttsService.speakSOSInfo(
      patientPrenom: _patientPrenom.isNotEmpty ? _patientPrenom : 'Patient',
      groupeSanguin: _patientGroupeSanguin,
      allergies: _patientAllergies,
    );

    // T=0 : Appel au 119
    _appeler119();
  }

  Future<void> _appeler119() async {
    final uri = Uri.parse('tel:119');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _annulerAlerte() {
    if (_emergencyActive) {
      setState(() => _emergencyActive = false);
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alerte annulée'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // ===================================================================
  // Build
  // ===================================================================

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ProfilBloc, ProfilState>(
          listener: (context, state) {
            if (state is ProfilSuccess) {
              _loadPatientData();
            }
          },
        ),
        BlocListener<SOSBloc, SOSState>(
          listener: (context, state) {
            if (state is SOSSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🚨 Alerte envoyée avec succès !'),
                  backgroundColor: AppColors.rouge,
                ),
              );
            } else if (state is SOSError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Erreur: ${state.message}'),
                  backgroundColor: Colors.red.shade800,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<SOSBloc, SOSState>(
        builder: (context, state) {
          if (_emergencyActive || state is SOSAlertActive) {
            return _buildEmergencyUI(context, state);
          }
          return _buildTriggerUI(context, state);
        },
      ),
    );
  }

  // ===================================================================
  // UI de déclenchement (bouton SOS avec compte à rebours)
  // ===================================================================

  Widget _buildTriggerUI(BuildContext context, SOSState state) {
    final isLoading = state is SOSLoading;
    final displayName = _patientPrenom.isNotEmpty ? _patientPrenom : 'Patient';

    return Scaffold(
      backgroundColor: AppColors.rouge,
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
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                  const Spacer(),
                  const Text(
                    'URGENCE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Consigne
                    Text(
                      'Appuyez 3 secondes\npour déclencher l\'alerte',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Bouton SOS avec compte à rebours
                    GestureDetector(
                      onTapDown: (_) => _onSOSHoldStart(),
                      onTapUp: (_) => _onSOSHoldCancel(),
                      onTapCancel: () => _onSOSHoldCancel(),
                      child: AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _isPressed ? 0.92 : _pulseAnimation.value,
                            child: child,
                          );
                        },
                        child: Container(
                          width: 220,
                          height: 220,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.3),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: Center(
                            child: SizedBox(
                              width: 200,
                              height: 200,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Cercle de progression
                                  if (_isPressed)
                                    SizedBox(
                                      width: 190,
                                      height: 190,
                                      child: CircularProgressIndicator(
                                        value: _countdownController.value,
                                        strokeWidth: 8,
                                        backgroundColor: AppColors.rougeClair,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          AppColors.rouge,
                                        ),
                                      ),
                                    ),

                                  // Icône SOS
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _isPressed
                                            ? Icons.warning_amber_rounded
                                            : Icons.emergency,
                                        color: AppColors.rouge,
                                        size: _isPressed ? 50 : 70,
                                      ),
                                      const SizedBox(height: 8),
                                      if (_isPressed)
                                        Text(
                                          '$_countdown',
                                          style: const TextStyle(
                                            color: AppColors.rouge,
                                            fontSize: 48,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      else
                                        const Text(
                                          'SOS',
                                          style: TextStyle(
                                            color: AppColors.rouge,
                                            fontSize: 42,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 4,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    if (isLoading) ...[
                      const SizedBox(height: 30),
                      const CircularProgressIndicator(color: Colors.white),
                    ],

                    const SizedBox(height: 40),

                    // Informations d'urgence
                    _buildInfoCard(context, displayName),

                    const SizedBox(height: 40),

                    // Instructions
                    Container(
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          _buildInstructionRow(Icons.phone, 'Appel au 119'),
                          const SizedBox(height: 12),
                          _buildInstructionRow(
                              Icons.location_on, 'Position GPS envoyée'),
                          const SizedBox(height: 12),
                          _buildInstructionRow(
                              Icons.people, 'Alertes aux personnes proches'),
                          const SizedBox(height: 12),
                          _buildInstructionRow(
                              Icons.qr_code, 'Pass Santé disponible'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Appel contact d'urgence
                    TextButton.icon(
                      onPressed: () async {
                        final uri = Uri.parse('tel:$_patientTelephone');
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri);
                        }
                      },
                      icon: const Icon(Icons.contact_emergency,
                          color: Colors.white),
                      label: const Text(
                        'Appeler mon contact d\'urgence',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
        ),
        const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, String displayName) {
    final allergiesStr = _patientAllergies.isNotEmpty
        ? _patientAllergies.join(', ')
        : 'Aucune';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, color: AppColors.rouge, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Patient: $displayName',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Groupe sanguin: $_patientGroupeSanguin | Allergies: $allergiesStr',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.8), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // UI d'urgence (alerte active)
  // ===================================================================

  Widget _buildEmergencyUI(BuildContext context, SOSState state) {
    final alertState = state is SOSAlertActive ? state : null;
    final smsFallbackSent = state is SOSSMSFallbackCompleted;
    final secondsRemaining = alertState?.secondsUntilSMSFallback ?? 60;
    final repondantsCount = alertState?.repondantsCount ?? 0;
    final isCancelled = alertState?.isCancelled ?? false;
    final isResolved = alertState?.isResolved ?? false;
    final address = alertState?.address;

    return Scaffold(
      backgroundColor: AppColors.rouge,
      body: SafeArea(
        child: isCancelled || isResolved
            ? _buildResolvedUI()
            : _buildActiveEmergencyUI(
                secondsRemaining, repondantsCount, smsFallbackSent, address),
      ),
    );
  }

  Widget _buildActiveEmergencyUI(
    int secondsRemaining,
    int repondantsCount,
    bool smsFallbackSent,
    String? address,
  ) {
    final displayName = _patientPrenom.isNotEmpty ? _patientPrenom : 'Patient';
    final allergiesStr = _patientAllergies.isNotEmpty
        ? _patientAllergies.join(', ')
        : 'Aucune';

    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconButton(
                onPressed: _annulerAlerte,
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Spacer(),
              const Row(
                children: [
                  Icon(Icons.wifi_tethering,
                      color: Colors.greenAccent, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'ALERTE ACTIVE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const SizedBox(width: 48),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Icône pulsante
                _buildPulsingSOSIcon(),

                const SizedBox(height: 20),

                const Text(
                  'Appel d\'urgence en cours',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Des secours ont été alertés',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 32),

                // Statut des actions
                _buildStatusTracker(smsFallbackSent),

                const SizedBox(height: 24),

                // Info patient + adresse
                _buildEmergencyPatientCard(
                  displayName: displayName,
                  allergiesStr: allergiesStr,
                  address: address,
                ),

                const SizedBox(height: 24),

                // Compte à rebours SMS
                _buildSMSFallbackTimer(secondsRemaining),

                const SizedBox(height: 24),

                // Répondants
                _buildRespondersCard(repondantsCount),

                const SizedBox(height: 24),

                // Pass Santé
                _buildPassSanteCard(displayName, allergiesStr),

                const SizedBox(height: 32),

                // Bouton annuler
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _annulerAlerte,
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text(
                      'ANNULER L\'ALERTE',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPulsingSOSIcon() {
    return AnimatedBuilder(
      animation: _sosButtonPulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 1.0 + (_sosButtonPulseController.value * 0.1),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.2),
            ),
            child: const Icon(
              Icons.emergency,
              size: 56,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusTracker(bool smsFallbackSent) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suivi des actions',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildStatusItem('Appel au 119', true, 'Composé', Icons.phone),
          const SizedBox(height: 12),
          _buildStatusItem(
            'Position GPS',
            _latitude != 0,
            _latitude != 0 ? 'Envoyée' : 'En cours...',
            Icons.location_on,
          ),
          const SizedBox(height: 12),
          _buildStatusItem(
            'Alerte communautaire',
            true,
            'Active',
            Icons.people,
          ),
          const SizedBox(height: 12),
          _buildStatusItem(
            'SMS de secours',
            smsFallbackSent,
            smsFallbackSent ? 'Envoyé' : 'En attente (60s)',
            Icons.sms,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
      String label, bool done, String status, IconData icon) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: done
                ? Colors.greenAccent.withOpacity(0.2)
                : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            done ? Icons.check : icon,
            color: done ? Colors.greenAccent : Colors.white.withOpacity(0.7),
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: done
                ? Colors.greenAccent.withOpacity(0.2)
                : Colors.amber.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: done ? Colors.greenAccent : Colors.amber,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmergencyPatientCard({
    required String displayName,
    required String allergiesStr,
    String? address,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: AppColors.rouge),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$displayName · $_patientGroupeSanguin',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Allergies: $allergiesStr',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7), fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Adresse lisible (Nominatim)
          if (address != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on,
                    color: Colors.white.withOpacity(0.7), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    address,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on,
                    color: Colors.amber.withOpacity(0.7), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSMSFallbackTimer(int secondsRemaining) {
    final progress = secondsRemaining / 60;
    final isUrgent = secondsRemaining <= 10;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:
            isUrgent ? Colors.red.shade900.withOpacity(0.5) : Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: isUrgent ? Border.all(color: Colors.red.shade400, width: 2) : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.timer,
                color: isUrgent
                    ? Colors.red.shade300
                    : Colors.white.withOpacity(0.8),
                size: 22,
              ),
              const SizedBox(width: 12),
              Text(
                'SMS de secours automatique',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                isUrgent ? Colors.red.shade400 : Colors.amber,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            secondsRemaining > 0
                ? 'SMS envoyé au contact d\'urgence dans ${secondsRemaining}s'
                : '⚠️ SMS de secours envoyé au contact d\'urgence',
            style: TextStyle(
              color: isUrgent
                  ? Colors.red.shade300
                  : Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRespondersCard(int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: count > 0
            ? Colors.greenAccent.withOpacity(0.1)
            : Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: count > 0
            ? Border.all(color: Colors.greenAccent.withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          Icon(
            count > 0 ? Icons.people_alt : Icons.people_outline,
            color:
                count > 0 ? Colors.greenAccent : Colors.white.withOpacity(0.7),
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count > 0
                      ? '$count secouriste${count > 1 ? 's' : ''} en chemin'
                      : 'Aucun secouriste pour le moment',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  count > 0
                      ? 'Des personnes proches viennent vous aider'
                      : 'En attente de répondants dans la zone...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (count > 0)
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: Colors.greenAccent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPassSanteCard(String displayName, String allergiesStr) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.qr_code_scanner, color: AppColors.rouge, size: 22),
              const SizedBox(width: 12),
              const Text(
                'Pass Santé',
                style: TextStyle(
                  color: AppColors.rouge,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'À JOUR',
                  style: TextStyle(
                    color: Colors.green,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Montrez ce QR Code aux secouristes',
            style: TextStyle(color: Colors.black54, fontSize: 14),
          ),
          const SizedBox(height: 16),
          PassSanteWidget(
            qrData:
                'VITALINK:EMERGENCY:$displayName:$_patientGroupeSanguin:ALLERGIE:$allergiesStr',
            size: 200,
          ),
        ],
      ),
    );
  }

  Widget _buildResolvedUI() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 100,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              'Alerte terminée',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'L\'alerte a été annulée ou résolue.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                context.read<SOSBloc>().add(const SOSReset());
                setState(() => _emergencyActive = false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.rouge,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Retour à l\'accueil',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
