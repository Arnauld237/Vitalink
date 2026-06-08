part of 'sos_bloc.dart';

abstract class SOSEvent extends Equatable {
  const SOSEvent();

  @override
  List<Object?> get props => [];
}

/// Déclenche une alerte SOS (T=0)
class SOSTriggered extends SOSEvent {
  final SOSAlert alert;
  const SOSTriggered(this.alert);

  @override
  List<Object?> get props => [alert];
}

/// Met à jour la présence utilisateur
class SOSPresenceUpdated extends SOSEvent {
  final UserPresence presence;
  const SOSPresenceUpdated(this.presence);

  @override
  List<Object?> get props => [presence];
}

/// Demande à écouter les alertes à proximité
class SOSWatchNearbyRequested extends SOSEvent {
  final String geohash;
  const SOSWatchNearbyRequested(this.geohash);

  @override
  List<Object?> get props => [geohash];
}

/// Alertes à proximité mises à jour
class SOSNearbyAlertsChanged extends SOSEvent {
  final List<SOSAlert> alerts;
  const SOSNearbyAlertsChanged(this.alerts);

  @override
  List<Object?> get props => [alerts];
}

/// Position GPS acquise (T=3s)
class SOSPositionAcquired extends SOSEvent {
  final double latitude;
  final double longitude;
  const SOSPositionAcquired(this.latitude, this.longitude);

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Tic du timer de mise à jour de position (toutes les 30s)
class SOSPositionTimerTick extends SOSEvent {
  final double latitude;
  final double longitude;
  const SOSPositionTimerTick(this.latitude, this.longitude);

  @override
  List<Object?> get props => [latitude, longitude];
}

/// Tic du timer SMS fallback (toutes les secondes, 60s max)
class SOSSMSFallbackTick extends SOSEvent {
  final int secondsRemaining;
  const SOSSMSFallbackTick(this.secondsRemaining);

  @override
  List<Object?> get props => [secondsRemaining];
}

/// Annule l'alerte SOS en cours
class SOSCancelAlert extends SOSEvent {
  final String alertId;
  const SOSCancelAlert(this.alertId);

  @override
  List<Object?> get props => [alertId];
}

/// Accepte une alerte en tant que répondant
class SOSAcceptAlert extends SOSEvent {
  final String alertId;
  final String userId;
  const SOSAcceptAlert(this.alertId, this.userId);

  @override
  List<Object?> get props => [alertId, userId];
}

/// Résout une alerte
class SOSResolveAlert extends SOSEvent {
  final String alertId;
  const SOSResolveAlert(this.alertId);

  @override
  List<Object?> get props => [alertId];
}

/// Répondants à proximité trouvés (T=4s)
class SOSRespondersFound extends SOSEvent {
  final List<UserPresence> responders;
  const SOSRespondersFound(this.responders);

  @override
  List<Object?> get props => [responders];
}

/// SMS de secours envoyé (T=60s)
class SOSSMSFallbackSent extends SOSEvent {
  final bool success;
  const SOSSMSFallbackSent(this.success);

  @override
  List<Object?> get props => [success];
}

/// Réinitialise l'état SOS
class SOSReset extends SOSEvent {
  const SOSReset();
}
