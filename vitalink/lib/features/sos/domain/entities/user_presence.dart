import 'package:equatable/equatable.dart';

/// Entité Présence utilisateur temps réel
class UserPresence extends Equatable {
  final String userId;
  final double latitude;
  final double longitude;
  final String geohash;
  final DateTime derniereMAJ;
  final bool estDisponible;
  final String roleSante; // patient, agent_sante, medecin, secouriste

  const UserPresence({
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.geohash,
    required this.derniereMAJ,
    required this.estDisponible,
    required this.roleSante,
  });

  @override
  List<Object?> get props => [
        userId,
        latitude,
        longitude,
        geohash,
        derniereMAJ,
        estDisponible,
        roleSante,
      ];
}
