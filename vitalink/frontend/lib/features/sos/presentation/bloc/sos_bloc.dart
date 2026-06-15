import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:vitalink/core/errors/failures.dart';
import 'package:vitalink/core/services/nominatim_service.dart';
import 'package:vitalink/core/utils/geohash.dart';
import 'package:vitalink/features/sos/domain/entities/sos_alert.dart';
import 'package:vitalink/features/sos/domain/entities/user_presence.dart';
import 'package:vitalink/features/sos/domain/usecases/cancel_alert.dart';
import 'package:vitalink/features/sos/domain/usecases/get_nearby_responders.dart';
import 'package:vitalink/features/sos/domain/usecases/resolve_alert.dart';
import 'package:vitalink/features/sos/domain/usecases/send_sms_fallback.dart';
import 'package:vitalink/features/sos/domain/usecases/trigger_emergency.dart';
import 'package:vitalink/features/sos/domain/usecases/update_alert_position.dart';
import 'package:vitalink/features/sos/domain/usecases/update_presence.dart';
import 'package:vitalink/features/sos/domain/usecases/watch_nearby_alerts.dart';

part 'sos_event.dart';
part 'sos_state.dart';

class SOSBloc extends Bloc<SOSEvent, SOSState> {
  SOSBloc({
    required TriggerEmergencyUseCase triggerEmergency,
    required UpdatePresenceUseCase updatePresence,
    required WatchNearbyAlertsUseCase watchNearbyAlerts,
    required SendSMSFallbackUseCase sendSMSFallback,
    required GetNearbyRespondersUseCase getNearbyResponders,
    required CancelAlertUseCase cancelAlert,
    required ResolveAlertUseCase resolveAlert,
    required UpdateAlertPositionUseCase updateAlertPosition,
    NominatimService? nominatimService,
  })  : _triggerEmergency = triggerEmergency,
        _updatePresence = updatePresence,
        _watchNearbyAlerts = watchNearbyAlerts,
        _sendSMSFallbackUseCase = sendSMSFallback,
        _getNearbyResponders = getNearbyResponders,
        _cancelAlertUseCase = cancelAlert,
        _resolveAlertUseCase = resolveAlert,
        _updateAlertPositionUseCase = updateAlertPosition,
        _nominatimService = nominatimService ?? NominatimService(),
        _logger = Logger(
          filter: DevelopmentFilter(),
          printer: SimplePrinter(printTime: true),
        ),
        super(const SOSInitial()) {
    on<SOSTriggered>(_onTriggered);
    on<SOSPresenceUpdated>(_onPresenceUpdated);
    on<SOSWatchNearbyRequested>(_onWatchNearbyRequested);
    on<SOSNearbyAlertsChanged>(_onNearbyAlertsChanged);
    on<SOSPositionAcquired>(_onPositionAcquired);
    on<SOSPositionTimerTick>(_onPositionTimerTick);
    on<SOSSMSFallbackTick>(_onSMSFallbackTick);
    on<SOSCancelAlert>(_onCancelAlert);
    on<SOSAcceptAlert>(_onAcceptAlert);
    on<SOSResolveAlert>(_onResolveAlert);
    on<SOSRespondersFound>(_onRespondersFound);
    on<SOSSMSFallbackSent>(_onSMSFallbackSent);
    on<SOSReset>(_onReset);
  }

  final TriggerEmergencyUseCase _triggerEmergency;
  final UpdatePresenceUseCase _updatePresence;
  final WatchNearbyAlertsUseCase _watchNearbyAlerts;
  final SendSMSFallbackUseCase _sendSMSFallbackUseCase;
  final GetNearbyRespondersUseCase _getNearbyResponders;
  final CancelAlertUseCase _cancelAlertUseCase;
  final ResolveAlertUseCase _resolveAlertUseCase;
  final UpdateAlertPositionUseCase _updateAlertPositionUseCase;
  final NominatimService _nominatimService;
  final Logger _logger;

  StreamSubscription<Either<Failure, List<SOSAlert>>>? _alertsSubscription;
  Timer? _positionTimer;
  Timer? _smsFallbackTimer;
  Timer? _responderSearchTimer;
  int _smsFallbackSeconds = 60;
  String? _currentAlertId;
  double _currentLatitude = 0;
  double _currentLongitude = 0;
  String _currentUserId = '';
  String _currentUserPrenom = '';
  String _currentUserGroupeSanguin = 'O+';
  List<String> _currentUserAllergies = [];
  String _currentUserTelephone = '';
  String _currentUserRoleSante = 'patient';

  /// Configure les informations du patient avant déclenchement
  void configurePatient({
    required String userId,
    required String prenom,
    String groupeSanguin = 'O+',
    List<String> allergies = const [],
    String telephone = '',
    String roleSante = 'patient',
  }) {
    _currentUserId = userId;
    _currentUserPrenom = prenom;
    _currentUserGroupeSanguin = groupeSanguin;
    _currentUserAllergies = allergies;
    _currentUserTelephone = telephone;
    _currentUserRoleSante = roleSante;
  }

  // ===================================================================
  // Gestionnaires d'événements
  // ===================================================================

  /// T=0 : Déclenchement de l'alerte après appui prolongé 3s
  Future<void> _onTriggered(SOSTriggered event, Emitter<SOSState> emit) async {
    emit(const SOSLoading());

    // T=0 : Feedback haptique fort
    await HapticFeedback.heavyImpact();

    // T=3s : Acquisition GPS
    _logger.i('[SOS] T=0s : Acquisition GPS...');
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _currentLatitude = position.latitude;
      _currentLongitude = position.longitude;
    } catch (e) {
      _logger.w('[SOS] GPS indisponible, fallback dernière position');
      final lastPosition = await Geolocator.getLastKnownPosition();
      if (lastPosition != null) {
        _currentLatitude = lastPosition.latitude;
        _currentLongitude = lastPosition.longitude;
      }
    }

    final geohash = Geohash.encode(_currentLatitude, _currentLongitude);

    // T=3s : Création de l'alerte
    _logger.i('[SOS] T=3s : Création alerte...');
    final alert = SOSAlert(
      id: '',
      patientId: _currentUserId,
      patientPrenom: _currentUserPrenom,
      patientGroupeSanguin: _currentUserGroupeSanguin,
      patientAllergies: _currentUserAllergies,
      patientTraitements: const [],
      latitude: _currentLatitude,
      longitude: _currentLongitude,
      geohash: geohash,
      rayon: event.alert.rayon,
      statut: SOSStatus.actif,
      declencheA: DateTime.now(),
      repondants: const [],
    );

    final result = await _triggerEmergency(alert);

    result.fold(
      (failure) {
        _logger.e('[SOS] Échec création alerte: $failure');
        emit(SOSError(message: failure.message));
      },
      (alertId) async {
        _currentAlertId = alertId;
        _logger.i('[SOS] T=3s : Alerte créée avec ID: $alertId');

        // T=4s : Reverse geocoding — obtenir l'adresse lisible
        String? address;
        try {
          address = await _nominatimService.reverseGeocode(
            latitude: _currentLatitude,
            longitude: _currentLongitude,
          );
          if (address != null) {
            _logger.i('[SOS] Adresse trouvée: $address');
          }
        } catch (e) {
          _logger.w('[SOS] Reverse geocode échoué: $e');
        }

        // T=4s : Mise à jour présence
        _updateUserPresence();

        // T=5s : Recherche de répondants à proximité
        _searchNearbyResponders();

        // État actif avec adresse
        emit(SOSAlertActive(
          alertId: alertId,
          patientPrenom: _currentUserPrenom,
          patientGroupeSanguin: _currentUserGroupeSanguin,
          patientAllergies: _currentUserAllergies,
          latitude: _currentLatitude,
          longitude: _currentLongitude,
          address: address,
          rayon: event.alert.rayon,
          declencheA: DateTime.now(),
        ));

        // T=5s : Démarrer timer position (toutes les 30s)
        _startPositionTimer();

        // T=0 à T=60s : Démarrer timer SMS fallback
        _startSMSFallbackTimer();

        // Recherche de répondants toutes les 15s
        _startResponderSearchTimer();
      },
    );
  }

  /// Met à jour la présence utilisateur
  Future<void> _updateUserPresence() async {
    final presence = UserPresence(
      userId: _currentUserId,
      latitude: _currentLatitude,
      longitude: _currentLongitude,
      geohash: Geohash.encode(_currentLatitude, _currentLongitude),
      derniereMAJ: DateTime.now(),
      estDisponible: false,
      roleSante: _currentUserRoleSante,
    );
    await _updatePresence(presence);
  }

  /// Recherche les répondants à proximité (T=5s puis toutes les 15s)
  Future<void> _searchNearbyResponders() async {
    if (_currentAlertId == null) return;

    final result = await _getNearbyResponders(
      GetNearbyRespondersParams(
        latitude: _currentLatitude,
        longitude: _currentLongitude,
        rayonMetres: 100, // Rayon de 100m pour les répondants
      ),
    );

    result.fold(
      (failure) {
        _logger.w('[SOS] Recherche répondants échouée: $failure');
      },
      (responders) {
        _logger.i('[SOS] ${responders.length} répondants trouvés');
        add(SOSRespondersFound(responders));
      },
    );
  }

  /// Timer de mise à jour de position (toutes les 30s)
  void _startPositionTimer() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );
        _currentLatitude = position.latitude;
        _currentLongitude = position.longitude;
        add(SOSPositionTimerTick(position.latitude, position.longitude));
      } catch (_) {}
    });
  }

  /// Timer de recherche de répondants (toutes les 15s)
  void _startResponderSearchTimer() {
    _responderSearchTimer?.cancel();
    _responderSearchTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _searchNearbyResponders(),
    );
  }

  /// Timer de compte à rebours SMS fallback (60s)
  void _startSMSFallbackTimer() {
    _smsFallbackSeconds = 60;
    _smsFallbackTimer?.cancel();
    _smsFallbackTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _smsFallbackSeconds--;
      add(SOSSMSFallbackTick(_smsFallbackSeconds));

      if (_smsFallbackSeconds <= 0) {
        _smsFallbackTimer?.cancel();
        _sendSMSFallback();
      }
    });
  }

  /// Envoie le SMS de secours (T=60s)
  Future<void> _sendSMSFallback() async {
    if (_currentAlertId == null) return;
    _logger.w('[SOS] T=60s : Envoi SMS fallback...');

    if (_currentUserTelephone.isEmpty) {
      _logger.w('[SOS] Aucun téléphone configuré, SMS impossible');
      add(const SOSSMSFallbackSent(false));
      return;
    }

    final result = await _sendSMSFallbackUseCase(
      SendSMSFallbackParams(
        telephone: _currentUserTelephone,
        patientPrenom: _currentUserPrenom,
        latitude: _currentLatitude,
        longitude: _currentLongitude,
        groupeSanguin: _currentUserGroupeSanguin,
        allergies: _currentUserAllergies,
      ),
    );

    result.fold(
      (failure) {
        _logger.e('[SOS] Échec SMS fallback: $failure');
        add(SOSSMSFallbackSent(false));
      },
      (success) {
        _logger.i('[SOS] SMS fallback résultat: $success');
        add(SOSSMSFallbackSent(success));
      },
    );
  }

  /// T=3s : Position acquise
  Future<void> _onPositionAcquired(
      SOSPositionAcquired event, Emitter<SOSState> emit) async {
    _currentLatitude = event.latitude;
    _currentLongitude = event.longitude;
  }

  /// Timer position : mise à jour toutes les 30s
  Future<void> _onPositionTimerTick(
      SOSPositionTimerTick event, Emitter<SOSState> emit) async {
    if (_currentAlertId == null) return;

    // Mettre à jour la présence utilisateur
    await _updatePresence(UserPresence(
      userId: _currentUserId,
      latitude: event.latitude,
      longitude: event.longitude,
      geohash: Geohash.encode(event.latitude, event.longitude),
      derniereMAJ: DateTime.now(),
      estDisponible: false,
      roleSante: _currentUserRoleSante,
    ));

    // Mettre à jour la position de l'alerte dans la base sos_alerts
    final posResult = await _updateAlertPositionUseCase(
      UpdateAlertPositionParams(
        alertId: _currentAlertId!,
        latitude: event.latitude,
        longitude: event.longitude,
      ),
    );
    posResult.fold(
      (failure) =>
          _logger.w('[SOS] Mise à jour position alerte échouée: $failure'),
      (_) {},
    );

    if (state is SOSAlertActive) {
      final current = state as SOSAlertActive;
      emit(current.copyWith(
        latitude: event.latitude,
        longitude: event.longitude,
      ));
    }
  }

  /// Timer SMS : mise à jour du compte à rebours
  void _onSMSFallbackTick(
      SOSSMSFallbackTick event, Emitter<SOSState> emit) {
    if (state is SOSAlertActive) {
      final current = state as SOSAlertActive;
      emit(current.copyWith(secondsUntilSMSFallback: event.secondsRemaining));
    }
  }

  /// Annulation de l'alerte — appelle le repository pour mettre à jour la DB
  Future<void> _onCancelAlert(
      SOSCancelAlert event, Emitter<SOSState> emit) async {
    _logger.i('[SOS] Annulation alerte ${event.alertId}');
    _stopTimers();

    // Appel repository pour annuler dans la base de données
    final result = await _cancelAlertUseCase(event.alertId);
    result.fold(
      (failure) {
        _logger.e('[SOS] Échec annulation DB: $failure');
        emit(const SOSError(message: "Impossible d'annuler l'alerte"));
      },
      (_) {
        _logger.i('[SOS] Alerte annulée dans la DB');
      },
    );

    if (state is SOSAlertActive) {
      final current = state as SOSAlertActive;
      emit(current.copyWith(isCancelled: true, positionUpdatesActive: false));
    }

    // Restaurer la disponibilité
    await _updatePresence(UserPresence(
      userId: _currentUserId,
      latitude: _currentLatitude,
      longitude: _currentLongitude,
      geohash: Geohash.encode(_currentLatitude, _currentLongitude),
      derniereMAJ: DateTime.now(),
      estDisponible: true,
      roleSante: _currentUserRoleSante,
    ));
  }

  /// Acceptation d'une alerte (répondant)
  Future<void> _onAcceptAlert(
      SOSAcceptAlert event, Emitter<SOSState> emit) async {
    _logger.i('[SOS] Répondant ${event.userId} accepte alerte ${event.alertId}');
    // La logique d'acceptation est gérée par la page répondant
  }

  /// Résolution d'une alerte — appelle le repository pour mettre à jour la DB
  Future<void> _onResolveAlert(
      SOSResolveAlert event, Emitter<SOSState> emit) async {
    _logger.i('[SOS] Résolution alerte ${event.alertId}');
    _stopTimers();

    // Appel repository pour résoudre dans la base de données
    final result = await _resolveAlertUseCase(event.alertId);
    result.fold(
      (failure) {
        _logger.e('[SOS] Échec résolution DB: $failure');
        emit(const SOSError(message: "Impossible de résoudre l'alerte"));
      },
      (_) {
        _logger.i('[SOS] Alerte résolue dans la DB');
      },
    );

    if (state is SOSAlertActive) {
      final current = state as SOSAlertActive;
      emit(current.copyWith(isResolved: true, positionUpdatesActive: false));
    }
  }

  /// Répondants trouvés
  void _onRespondersFound(
      SOSRespondersFound event, Emitter<SOSState> emit) {
    if (state is SOSAlertActive) {
      final current = state as SOSAlertActive;
      emit(current.copyWith(repondantsCount: event.responders.length));
    }
  }

  /// SMS fallback envoyé
  void _onSMSFallbackSent(
      SOSSMSFallbackSent event, Emitter<SOSState> emit) {
    if (state is SOSAlertActive) {
      final current = state as SOSAlertActive;
      emit(current.copyWith(smsFallbackSent: true));
    }
    emit(SOSSMSFallbackCompleted(
        success: event.success, alertId: _currentAlertId ?? ''));
  }

  /// Réinitialisation
  void _onReset(SOSReset event, Emitter<SOSState> emit) {
    _stopTimers();
    _currentAlertId = null;
    _smsFallbackSeconds = 60;
    emit(const SOSInitial());
  }

  // ===================================================================
  // Gestionnaires existants
  // ===================================================================

  Future<void> _onPresenceUpdated(
      SOSPresenceUpdated event, Emitter<SOSState> emit) async {
    await _updatePresence(event.presence);
  }

  void _onWatchNearbyRequested(
      SOSWatchNearbyRequested event, Emitter<SOSState> emit) {
    _alertsSubscription?.cancel();
    _alertsSubscription =
        _watchNearbyAlerts(event.geohash).listen((result) {
      result.fold(
        (failure) => add(SOSNearbyAlertsChanged(const [])),
        (alerts) => add(SOSNearbyAlertsChanged(alerts)),
      );
    });
  }

  void _onNearbyAlertsChanged(
      SOSNearbyAlertsChanged event, Emitter<SOSState> emit) {
    emit(SOSNearbyAlertsUpdated(event.alerts));
  }

  // ===================================================================
  // Utilitaires
  // ===================================================================

  void _stopTimers() {
    _positionTimer?.cancel();
    _positionTimer = null;
    _smsFallbackTimer?.cancel();
    _smsFallbackTimer = null;
    _responderSearchTimer?.cancel();
    _responderSearchTimer = null;
  }

  @override
  Future<void> close() {
    _stopTimers();
    _alertsSubscription?.cancel();
    return super.close();
  }
}
