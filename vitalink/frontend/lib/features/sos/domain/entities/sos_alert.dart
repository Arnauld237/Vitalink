import 'package:equatable/equatable.dart';

/// Statut d'une alerte SOS
enum SOSStatus {
  actif,
  prisEnCharge,
  annule,
  resolu,
}

/// Entité Alerte SOS Communautaire
class SOSAlert extends Equatable {
  const SOSAlert({
    required this.id,
    required this.patientId,
    required this.patientPrenom,
    required this.patientGroupeSanguin,
    required this.patientAllergies,
    required this.patientTraitements,
    required this.latitude,
    required this.longitude,
    required this.geohash,
    required this.rayon,
    required this.statut,
    required this.declencheA,
    required this.repondants,
    this.prisEnChargeA,
    this.prisEnChargePar,
    this.passQRCodeData,
  });

  final String id;
  final String patientId;
  final String patientPrenom;
  final String patientGroupeSanguin;
  final List<String> patientAllergies;
  final List<String> patientTraitements;
  final double latitude;
  final double longitude;
  final String geohash;
  final int rayon; // en mètres (50 ou 100)
  final SOSStatus statut;
  final DateTime declencheA;
  final DateTime? prisEnChargeA;
  final String? prisEnChargePar;
  final List<String> repondants;
  final String? passQRCodeData; // HTML Base64 du Pass Santé

  @override
  List<Object?> get props => [
        id,
        patientId,
        patientPrenom,
        patientGroupeSanguin,
        patientAllergies,
        patientTraitements,
        latitude,
        longitude,
        geohash,
        rayon,
        statut,
        declencheA,
        prisEnChargeA,
        prisEnChargePar,
        repondants,
        passQRCodeData,
      ];
}
