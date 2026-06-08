import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/sos_alert.dart';
import '../repositories/sos_repository.dart';

class WatchNearbyAlertsUseCase {
  final SOSRepository repository;

  WatchNearbyAlertsUseCase(this.repository);

  Stream<Either<Failure, List<SOSAlert>>> call(String geohash) {
    return repository.watchNearbyAlerts(geohash);
  }
}
