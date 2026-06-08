import '../../domain/entities/sos_alert.dart';

class SOSAlertModel extends SOSAlert {
  const SOSAlertModel({
    required super.id,
    required super.patientId,
    required super.patientPrenom,
    required super.patientGroupeSanguin,
    required super.patientAllergies,
    required super.patientTraitements,
    required super.latitude,
    required super.longitude,
    required super.geohash,
    required super.rayon,
    required super.statut,
    required super.declencheA,
    super.prisEnChargeA,
    super.prisEnChargePar,
    required super.repondants,
    super.passQRCodeData,
  });

  factory SOSAlertModel.fromJson(Map<String, dynamic> json) {
    return SOSAlertModel(
      id: json['id']?.toString() ?? '',
      patientId: (json['patient_id'] as String?) ?? '',
      patientPrenom: (json['patient_prenom'] as String?) ?? '',
      patientGroupeSanguin: (json['patient_groupe_sanguin'] as String?) ?? '',
      patientAllergies: List<String>.from(
        (json['patient_allergies'] as List<dynamic>?) ?? [],
      ),
      patientTraitements: List<String>.from(
        (json['patient_traitements'] as List<dynamic>?) ?? [],
      ),
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      geohash: (json['geohash'] as String?) ?? '',
      rayon: (json['rayon'] as int?) ?? 50,
      statut: SOSStatus.values.firstWhere(
        (e) => e.toString() == 'SOSStatus.${json['statut']}',
        orElse: () => SOSStatus.actif,
      ),
      declencheA: DateTime.parse(json['declenche_a'] as String),
      prisEnChargeA: json['pris_en_charge_a'] != null
          ? DateTime.parse(json['pris_en_charge_a'] as String)
          : null,
      prisEnChargePar: json['pris_en_charge_par'] as String?,
      repondants: List<String>.from(
        (json['repondants'] as List<dynamic>?) ?? [],
      ),
      passQRCodeData: json['pass_qr_code_data'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'patient_prenom': patientPrenom,
      'patient_groupe_sanguin': patientGroupeSanguin,
      'patient_allergies': patientAllergies,
      'patient_traitements': patientTraitements,
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'rayon': rayon,
      'statut': statut.toString().split('.').last,
      'declenche_a': declencheA.toIso8601String(),
      'pris_en_charge_a': prisEnChargeA?.toIso8601String(),
      'pris_en_charge_par': prisEnChargePar,
      'repondants': repondants,
      'pass_qr_code_data': passQRCodeData,
    };
  }
}
