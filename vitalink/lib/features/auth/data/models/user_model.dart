import '../../domain/entities/user_entity.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

/// Modèle utilisateur pour Supabase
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

  /// Crée un UserModel depuis un utilisateur Supabase Auth
  factory UserModel.fromSupabaseUser(supabase.User user) {
    return UserModel(
      id: user.id,
      email: user.email,
      phoneNumber: user.phone,
      displayName: user.userMetadata?['full_name'] as String?,
      photoURL: user.userMetadata?['avatar_url'] as String?,
      isEmailVerified: user.emailConfirmedAt != null,
      createdAt: DateTime.tryParse(user.createdAt),
      lastLoginAt: user.lastSignInAt != null 
          ? DateTime.tryParse(user.lastSignInAt!) 
          : null,
    );
  }

  /// Crée un UserModel depuis un JSON (Supabase Table)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      phoneNumber: json['phone_number'] as String?,
      displayName: json['display_name'] as String?,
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

  /// Convertit en Map pour Supabase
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
