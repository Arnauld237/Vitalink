import 'package:equatable/equatable.dart';

/// Entité utilisateur (domaine)
/// 
/// Représente un utilisateur authentifié dans l'application
class UserEntity extends Equatable {
  final String id;
  final String? email;
  final String? phoneNumber;
  final String? displayName;
  final String? photoURL;
  final bool isEmailVerified;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final String role; // 'patient', 'agent_sante', 'admin'

  const UserEntity({
    required this.id,
    this.email,
    this.phoneNumber,
    this.displayName,
    this.photoURL,
    this.isEmailVerified = false,
    this.createdAt,
    this.lastLoginAt,
    this.role = 'patient',
  });

  /// Vérifie si l'utilisateur est authentifié
  bool get isAuthenticated => id.isNotEmpty;

  /// Vérifie si l'utilisateur est un agent de santé
  bool get isAgentSante => role == 'agent_sante';

  /// Vérifie si l'utilisateur est admin
  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [
        id,
        email,
        phoneNumber,
        displayName,
        photoURL,
        isEmailVerified,
        createdAt,
        lastLoginAt,
        role,
      ];

  /// Copie l'entité avec de nouvelles valeurs
  UserEntity copyWith({
    String? id,
    String? email,
    String? phoneNumber,
    String? displayName,
    String? photoURL,
    bool? isEmailVerified,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    String? role,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      role: role ?? this.role,
    );
  }
}
