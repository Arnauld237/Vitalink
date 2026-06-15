part of 'sos_bloc.dart';

abstract class SOSState extends Equatable {
  const SOSState();

  @override
  List<Object?> get props => [];
}

/// État initial
class SOSInitial extends SOSState {
  const SOSInitial();
}

/// Chargement en cours
class SOSLoading extends SOSState {
  const SOSLoading();
}

/// Alerte déclenchée avec succès
class SOSSuccess extends SOSState {
  final String alertId;
  const SOSSuccess({required this.alertId});

  @override
  List<Object?> get props => [alertId];
}

/// Erreur lors du déclenchement
class SOSError extends SOSState {
  final String message;
  const SOSError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Alertes à proximité mises à jour
class SOSNearbyAlertsUpdated extends SOSState {
  final List<SOSAlert> alerts;
  const SOSNearbyAlertsUpdated(this.alerts);

  @override
  List<Object?> get props => [alerts];
}

/// Alerte active — statut complet de l'alerte en cours
class SOSAlertActive extends SOSState {
  final String alertId;
  final String patientPrenom;
  final String patientGroupeSanguin;
  final List<String> patientAllergies;
  final double latitude;
  final double longitude;
  final String? address; // Adresse lisible (Nominatim reverse geocode)
  final int rayon;
  final DateTime declencheA;
  final int repondantsCount;
  final int secondsUntilSMSFallback; // 60 → 0
  final bool smsFallbackSent;
  final bool positionUpdatesActive;
  final bool isCancelled;
  final bool isResolved;

  const SOSAlertActive({
    required this.alertId,
    required this.patientPrenom,
    required this.patientGroupeSanguin,
    required this.patientAllergies,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.rayon,
    required this.declencheA,
    this.repondantsCount = 0,
    this.secondsUntilSMSFallback = 60,
    this.smsFallbackSent = false,
    this.positionUpdatesActive = true,
    this.isCancelled = false,
    this.isResolved = false,
  });

  SOSAlertActive copyWith({
    String? alertId,
    String? patientPrenom,
    String? patientGroupeSanguin,
    List<String>? patientAllergies,
    double? latitude,
    double? longitude,
    String? address,
    int? rayon,
    DateTime? declencheA,
    int? repondantsCount,
    int? secondsUntilSMSFallback,
    bool? smsFallbackSent,
    bool? positionUpdatesActive,
    bool? isCancelled,
    bool? isResolved,
  }) {
    return SOSAlertActive(
      alertId: alertId ?? this.alertId,
      patientPrenom: patientPrenom ?? this.patientPrenom,
      patientGroupeSanguin: patientGroupeSanguin ?? this.patientGroupeSanguin,
      patientAllergies: patientAllergies ?? this.patientAllergies,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      rayon: rayon ?? this.rayon,
      declencheA: declencheA ?? this.declencheA,
      repondantsCount: repondantsCount ?? this.repondantsCount,
      secondsUntilSMSFallback: secondsUntilSMSFallback ?? this.secondsUntilSMSFallback,
      smsFallbackSent: smsFallbackSent ?? this.smsFallbackSent,
      positionUpdatesActive: positionUpdatesActive ?? this.positionUpdatesActive,
      isCancelled: isCancelled ?? this.isCancelled,
      isResolved: isResolved ?? this.isResolved,
    );
  }

  @override
  List<Object?> get props => [
        alertId,
        patientPrenom,
        patientGroupeSanguin,
        patientAllergies,
        latitude,
        longitude,
        address,
        rayon,
        declencheA,
        repondantsCount,
        secondsUntilSMSFallback,
        smsFallbackSent,
        positionUpdatesActive,
        isCancelled,
        isResolved,
      ];
}

/// SMS de secours envoyé
class SOSSMSFallbackCompleted extends SOSState {
  final bool success;
  final String alertId;
  const SOSSMSFallbackCompleted({required this.success, required this.alertId});

  @override
  List<Object?> get props => [success, alertId];
}
