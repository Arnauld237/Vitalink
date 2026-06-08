import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';

/// DataSource distant pour l'authentification
/// 
/// Utilise Supabase Auth et Table 'users'
abstract class AuthRemoteDataSource {
  /// Récupère l'utilisateur actuel
  Future<UserModel?> getCurrentUser();

  /// Stream de l'état d'authentification
  Stream<UserModel?> get authStateChanges;

  /// Connexion avec email et mot de passe
  Future<UserModel> signInWithEmailAndPassword(String email, String password);

  /// Inscription avec email et mot de passe
  Future<UserModel> signUpWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  );

  /// Déconnexion
  Future<void> signOut();

  /// Réinitialisation du mot de passe
  Future<void> resetPassword(String email);

  /// Mise à jour du profil
  Future<UserModel> updateProfile({
    String? displayName,
    String? photoURL,
  });

  /// Suppression du compte
  Future<void> deleteAccount();
}

/// Implémentation Supabase
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _supabase;

  AuthRemoteDataSourceImpl({
    SupabaseClient? supabaseClient,
  }) : _supabase = supabaseClient ?? Supabase.instance.client;

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    
    // Récupérer les données supplémentaires depuis la table 'users'
    final response = await _supabase
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response != null) {
      return UserModel.fromJson(response);
    }
    
    return UserModel.fromSupabaseUser(user);
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _supabase.auth.onAuthStateChange.asyncMap((data) async {
      final user = data.user;
      if (user == null) return null;
      
      // Récupérer les données table 'users'
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        return UserModel.fromJson(response);
      }
      
      return UserModel.fromSupabaseUser(user);
    });
  }

  @override
  Future<UserModel> signInWithEmailAndPassword(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user == null) {
        throw const AuthException(message: 'Échec de la connexion');
      }
      
      // Mettre à jour la date de dernière connexion dans la table 'users'
      await _supabase.from('users').update({
        'last_login_at': DateTime.now().toIso8601String(),
      }).eq('id', response.user!.id);
      
      final user = await getCurrentUser();
      if (user == null) throw const AuthException(message: 'Utilisateur non trouvé après connexion');
      return user;
    } on AuthException catch (e) {
      throw AuthException(
        message: _mapSupabaseAuthError(e.message),
        code: e.message,
      );
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> signUpWithEmailAndPassword(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': displayName},
      );
      
      if (response.user == null) {
        throw const AuthException(message: 'Échec de l\'inscription');
      }
      
      // Créer le document utilisateur dans la table 'users'
      final userModel = UserModel(
        id: response.user!.id,
        email: email,
        displayName: displayName,
        createdAt: DateTime.now(),
        lastLoginAt: DateTime.now(),
        role: 'patient',
      );
      
      await _supabase.from('users').upsert(userModel.toJson());
      
      return userModel;
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw AuthException(message: e.toString());
    }
  }

  @override
  Future<UserModel> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException(message: 'Utilisateur non connecté');
    }
    
    final updates = <String, dynamic>{};
    if (displayName != null) updates['full_name'] = displayName;
    if (photoURL != null) updates['avatar_url'] = photoURL;
    
    if (updates.isNotEmpty) {
      await _supabase.auth.updateUser(UserAttributes(
        data: updates,
      ));
      
      // Mettre à jour la table 'users'
      final tableUpdates = <String, dynamic>{};
      if (displayName != null) tableUpdates['display_name'] = displayName;
      if (photoURL != null) tableUpdates['photo_url'] = photoURL;
      
      await _supabase.from('users').update(tableUpdates).eq('id', user.id);
    }
    
    final updatedUser = await getCurrentUser();
    if (updatedUser == null) throw const AuthException(message: 'Erreur lors de la récupération du profil mis à jour');
    return updatedUser;
  }

  @override
  Future<void> deleteAccount() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException(message: 'Utilisateur non connecté');
    }
    
    // Supprimer de la table 'users' (le trigger SQL pourrait aussi s'en charger)
    await _supabase.from('users').delete().eq('id', user.id);
    
    // Note: Supabase ne permet pas à un utilisateur de supprimer son propre compte Auth via le client SDK par défaut
    // Cela nécessite généralement une Edge Function avec la clé service_role ou une configuration spécifique.
    // Pour l'instant, on se déconnecte.
    await _supabase.auth.signOut();
  }

  /// Mappe les erreurs Supabase
  String _mapSupabaseAuthError(String message) {
    if (message.contains('Invalid login credentials')) {
      return 'Email ou mot de passe incorrect';
    }
    if (message.contains('User already registered')) {
      return 'Cet email est déjà utilisé';
    }
    return message;
  }
}
