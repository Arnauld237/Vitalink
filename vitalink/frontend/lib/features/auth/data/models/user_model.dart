import '../../domain/entities/user_entity.dart';

/// Modèle utilisateur pour l'API Django
/// 
/// Étend UserEntity avec les méthodes de sérialisation
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.email,
    super.phoneNumber,
    super.displayName,
    super.photoURL,
    super.isEmailVerified,
    super.createdAt,
    super.lastLoginAt,
    super.role,
  });

  /// Crée un UserModel depuis un JSON (Django API)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? json['pk']?.toString() ?? '',
      email: json['email'] as String?,
      phoneNumber: json['phone_number'] as String?,
      displayName: json['display_name'] as String? ?? json['username'] as String?,
      photoURL: json['photo_url'] as String?,
      isEmailVerified: json['is_email_verified'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
      role: json['role'] as String? ?? 'patient',
    );
  }

  /// Convertit en Map pour l'API Django
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone_number': phoneNumber,
      'display_name': displayName,
      'photo_url': photoURL,
      'is_email_verified': isEmailVerified,
      'created_at': createdAt?.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
      'role': role,
    };
  }

  /// Crée une copie avec de nouvelles valeurs
  @override
  UserModel copyWith({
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
    return UserModel(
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
