import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:vitalink/core/config/env.dart';
import 'package:vitalink/core/network/dio_client.dart';
import 'package:vitalink/core/services/nominatim_service.dart';
import 'package:vitalink/core/services/csv_service.dart';
import 'package:vitalink/core/services/pdf_service.dart';
import 'package:vitalink/core/services/tts_service.dart';
import 'package:vitalink/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vitalink/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:vitalink/features/auth/domain/repositories/auth_repository.dart';
import 'package:vitalink/features/auth/domain/usecases/get_current_user.dart';
import 'package:vitalink/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:vitalink/features/auth/domain/usecases/sign_out.dart';
import 'package:vitalink/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:vitalink/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:vitalink/features/pass_sante/data/datasources/pass_sante_local_datasource.dart';
import 'package:vitalink/features/pass_sante/data/repositories/pass_sante_repository_impl.dart';
import 'package:vitalink/features/pass_sante/domain/repositories/pass_sante_repository.dart';
import 'package:vitalink/features/pass_sante/domain/usecases/get_pass_sante.dart';
import 'package:vitalink/features/pass_sante/domain/usecases/save_pass_sante.dart';
import 'package:vitalink/features/profil/data/datasources/profil_remote_datasource.dart';
import 'package:vitalink/features/profil/data/repositories/profil_repository_impl.dart';
import 'package:vitalink/features/profil/domain/repositories/profil_repository.dart';
import 'package:vitalink/features/profil/domain/usecases/get_profil.dart';
import 'package:vitalink/features/profil/domain/usecases/update_profil.dart';
import 'package:vitalink/features/profil/presentation/bloc/profil_bloc.dart';
import 'package:vitalink/features/sos/data/datasources/sos_remote_datasource.dart';
import 'package:vitalink/features/sos/data/repositories/sos_repository_impl.dart';
import 'package:vitalink/features/sos/domain/repositories/sos_repository.dart';
import 'package:vitalink/features/sos/domain/usecases/cancel_alert.dart';
import 'package:vitalink/features/sos/domain/usecases/get_nearby_responders.dart';
import 'package:vitalink/features/sos/domain/usecases/resolve_alert.dart';
import 'package:vitalink/features/sos/domain/usecases/send_sms_fallback.dart';
import 'package:vitalink/features/sos/domain/usecases/trigger_emergency.dart';
import 'package:vitalink/features/sos/domain/usecases/update_alert_position.dart';
import 'package:vitalink/features/sos/domain/usecases/update_presence.dart';
import 'package:vitalink/features/sos/domain/usecases/watch_nearby_alerts.dart';
import 'package:vitalink/features/sos/presentation/bloc/sos_bloc.dart';
import 'package:vitalink/features/triage/data/datasources/triage_local_datasource.dart';
import 'package:vitalink/features/triage/data/datasources/triage_remote_datasource.dart';
import 'package:vitalink/features/triage/data/repositories/triage_repository_impl.dart';
import 'package:vitalink/features/triage/domain/repositories/triage_repository.dart';
import 'package:vitalink/features/triage/domain/usecases/analyse_symptomes.dart';
import 'package:vitalink/features/triage/domain/usecases/get_triage_history.dart';
import 'package:vitalink/features/triage/presentation/bloc/triage_bloc.dart';

/// Instance globale de GetIt pour l'injection de dépendances
final GetIt getIt = GetIt.instance;

/// Configure toutes les dépendances de l'application
Future<void> configureDependencies() async {
  // External
  getIt
    ..registerLazySingleton<Dio>(() => DioClient().dio)
    ..registerLazySingleton<FlutterSecureStorage>(
      () => const FlutterSecureStorage(),
    )
    ..registerLazySingleton<InternetConnectionChecker>(
      () => InternetConnectionChecker.instance,
    );

  // Core
  getIt
    ..registerLazySingleton<DioClient>(DioClient.new)
    ..registerLazySingleton<NominatimService>(NominatimService.new)
    ..registerLazySingleton<TTSService>(TTSService.new)
    ..registerLazySingleton<PDFService>(PDFService.new)
    ..registerLazySingleton<CSVService>(CSVService.new);

  // Features
  await _configureAuth();
  await _configureProfil();
  await _configureTriage();
  await _configureSOS();
  await _configurePassSante();
}

Future<void> _configureAuth() async {
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      httpClient: getIt(),
      storage: getIt(),
    ),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerLazySingleton(() => GetCurrentUserUseCase(getIt()));
  getIt.registerLazySingleton(() => SignInWithEmailUseCase(getIt()));
  getIt.registerLazySingleton(() => SignUpWithEmailUseCase(getIt()));
  getIt.registerLazySingleton(() => SignOutUseCase(getIt()));

  getIt.registerLazySingleton(
    () => AuthBloc(
      getCurrentUser: getIt(),
      signInWithEmail: getIt(),
      signUpWithEmail: getIt(),
      signOut: getIt(),
    ),
  );
}

Future<void> _configureProfil() async {
  getIt.registerLazySingleton<ProfilRemoteDataSource>(
    () => ProfilRemoteDataSourceImpl(
      httpClient: getIt(),
      storage: getIt(),
    ),
  );

  getIt.registerLazySingleton<ProfilRepository>(
    () => ProfilRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerLazySingleton(() => GetProfilUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateProfilUseCase(getIt()));

  getIt.registerLazySingleton(
    () => ProfilBloc(
      getProfil: getIt(),
      updateProfil: getIt(),
    ),
  );
}

Future<void> _configureSOS() async {
  getIt.registerLazySingleton<SOSRemoteDataSource>(
    () => SOSRemoteDataSourceImpl(
      httpClient: getIt(),
      storage: getIt(),
    ),
  );

  getIt.registerLazySingleton<SOSRepository>(
    () => SOSRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerLazySingleton(() => TriggerEmergencyUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdatePresenceUseCase(getIt()));
  getIt.registerLazySingleton(() => WatchNearbyAlertsUseCase(getIt()));
  getIt.registerLazySingleton(() => SendSMSFallbackUseCase(getIt()));
  getIt.registerLazySingleton(() => GetNearbyRespondersUseCase(getIt()));
  getIt.registerLazySingleton(() => CancelAlertUseCase(getIt()));
  getIt.registerLazySingleton(() => ResolveAlertUseCase(getIt()));
  getIt.registerLazySingleton(() => UpdateAlertPositionUseCase(getIt()));

  getIt.registerLazySingleton(
    () => SOSBloc(
      triggerEmergency: getIt(),
      updatePresence: getIt(),
      watchNearbyAlerts: getIt(),
      sendSMSFallback: getIt(),
      getNearbyResponders: getIt(),
      cancelAlert: getIt(),
      resolveAlert: getIt(),
      updateAlertPosition: getIt(),
    ),
  );
}

Future<void> _configurePassSante() async {
  getIt.registerLazySingleton<PassSanteLocalDataSource>(
    () => PassSanteLocalDataSourceImpl(box: Hive.box('pass_sante')),
  );

  getIt.registerLazySingleton<PassSanteRepository>(
    () => PassSanteRepositoryImpl(localDataSource: getIt()),
  );

  getIt.registerLazySingleton(() => GetPassSanteUseCase(getIt()));
  getIt.registerLazySingleton(() => SavePassSanteUseCase(getIt()));
}

Future<void> _configureTriage() async {
  getIt.registerLazySingleton<TriageLocalDataSource>(
    () => TriageLocalDataSourceImpl(box: Hive.box('triage_cache')),
  );

  getIt.registerLazySingleton<TriageRemoteDataSource>(
    () => TriageRemoteDataSourceImpl(
      httpClient: getIt(),
      storage: getIt(),
    ),
  );

  getIt.registerLazySingleton<TriageRepository>(
    () => TriageRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
    ),
  );

  getIt.registerLazySingleton(() => AnalyseSymptomesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetTriageHistoryUseCase(getIt()));

  getIt.registerLazySingleton(
    () => TriageBloc(
      analyseSymptomes: getIt(),
      getTriageHistory: getIt(),
    ),
  );
}

bool isRegistered<T extends Object>() {
  return getIt.isRegistered<T>();
}

T get<T extends Object>() {
  return getIt<T>();
}
