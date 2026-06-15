part of 'profil_bloc.dart';

/// Événements du ProfilBloc
abstract class ProfilEvent extends Equatable {
  const ProfilEvent();

  @override
  List<Object?> get props => [];
}

/// Charger le profil
class ProfilLoaded extends ProfilEvent {
  const ProfilLoaded();
}

/// Mettre à jour le profil
class ProfilUpdated extends ProfilEvent {
  final UpdateProfilParams params;

  const ProfilUpdated(this.params);

  @override
  List<Object?> get props => [params];
}
