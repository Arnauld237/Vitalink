part of 'auth_bloc.dart';

/// Événements du AuthBloc
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Vérifier l'état d'authentification
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Connexion avec email
class AuthSignedIn extends AuthEvent {
  final String email;
  final String password;

  const AuthSignedIn({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

/// Inscription avec email
class AuthSignedUp extends AuthEvent {
  final String email;
  final String password;
  final String displayName;

  const AuthSignedUp({
    required this.email,
    required this.password,
    required this.displayName,
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

/// Déconnexion
class AuthSignedOut extends AuthEvent {
  const AuthSignedOut();
}

/// Changement d'utilisateur (depuis le stream)
class AuthUserChanged extends AuthEvent {
  final UserEntity? user;

  const AuthUserChanged(this.user);

  @override
  List<Object?> get props => [user];
}
