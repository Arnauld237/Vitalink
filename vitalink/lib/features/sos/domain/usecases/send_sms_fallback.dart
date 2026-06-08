import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/sos_repository.dart';

/// Paramètres pour l'envoi du SMS de secours
class SendSMSFallbackParams {
  final String telephone;
  final String patientPrenom;
  final double latitude;
  final double longitude;
  final String groupeSanguin;
  final List<String> allergies;

  const SendSMSFallbackParams({
    required this.telephone,
    required this.patientPrenom,
    required this.latitude,
    required this.longitude,
    required this.groupeSanguin,
    required this.allergies,
  });
}

/// Envoie un SMS de secours via Africa's Talking après 60s sans réponse
class SendSMSFallbackUseCase implements UseCase<bool, SendSMSFallbackParams> {
  final SOSRepository repository;

  SendSMSFallbackUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(SendSMSFallbackParams params) {
    return repository.sendSMSFallback(
      telephone: params.telephone,
      patientPrenom: params.patientPrenom,
      latitude: params.latitude,
      longitude: params.longitude,
      groupeSanguin: params.groupeSanguin,
      allergies: params.allergies,
    );
  }
}
