import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_presence.dart';
import '../repositories/sos_repository.dart';

/// Paramètres pour la recherche de répondants à proximité
class GetNearbyRespondersParams {
  final double latitude;
  final double longitude;
  final int rayonMetres;

  const GetNearbyRespondersParams({
    required this.latitude,
    required this.longitude,
    required this.rayonMetres,
  });
}

/// Récupère les utilisateurs disponibles à proximité d'une position
class GetNearbyRespondersUseCase {
  final SOSRepository repository;

  GetNearbyRespondersUseCase(this.repository);

  Future<Either<Failure, List<UserPresence>>> call(
    GetNearbyRespondersParams params,
  ) {
    return repository.getNearbyResponders(
      latitude: params.latitude,
      longitude: params.longitude,
      rayonMetres: params.rayonMetres,
    );
  }
}
