import '../../domain/entities/user_presence.dart';

class UserPresenceModel extends UserPresence {
  const UserPresenceModel({
    required super.userId,
    required super.latitude,
    required super.longitude,
    required super.geohash,
    required super.derniereMAJ,
    required super.estDisponible,
    required super.roleSante,
  });

  factory UserPresenceModel.fromJson(Map<String, dynamic> json) {
    return UserPresenceModel(
      userId: (json['user_id'] as String?) ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      geohash: (json['geohash'] as String?) ?? '',
      derniereMAJ: DateTime.parse(json['derniere_maj'] as String),
      estDisponible: (json['est_disponible'] as bool?) ?? true,
      roleSante: (json['role_sante'] as String?) ?? 'patient',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'latitude': latitude,
      'longitude': longitude,
      'geohash': geohash,
      'derniere_maj': derniereMAJ.toIso8601String(),
      'est_disponible': estDisponible,
      'role_sante': roleSante,
    };
  }
}
