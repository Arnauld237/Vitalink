part of 'profil_bloc.dart';

/// États du ProfilBloc
abstract class ProfilState extends Equatable {
  const ProfilState();

  @override
  List<Object?> get props => [];
}

/// État initial
class ProfilInitial extends ProfilState {
  const ProfilInitial();
}

/// Chargement en cours
class ProfilLoading extends ProfilState {
  const ProfilLoading();
}

/// Succès avec le profil
class ProfilSuccess extends ProfilState {
  final ProfilEntity? profil;

  const ProfilSuccess({this.profil});

  @override
  List<Object?> get props => [profil];
}

/// Erreur
class ProfilError extends ProfilState {
  final String message;

  const ProfilError({required this.message});

  @override
  List<Object?> get props => [message];
}
