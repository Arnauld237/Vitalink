import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profil_model.dart';

abstract class ProfilRemoteDataSource {
  Future<ProfilModel?> getProfil(String userId);
  Future<void> updateProfil(ProfilModel profil);
}

class ProfilRemoteDataSourceImpl implements ProfilRemoteDataSource {
  final SupabaseClient _supabase;

  ProfilRemoteDataSourceImpl({SupabaseClient? supabaseClient})
      : _supabase = supabaseClient ?? Supabase.instance.client;

  @override
  Future<ProfilModel?> getProfil(String userId) async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
        
    if (response == null) return null;
    return ProfilModel.fromJson(response);
  }

  @override
  Future<void> updateProfil(ProfilModel profil) async {
    await _supabase.from('profiles').upsert(profil.toJson());
  }
}
