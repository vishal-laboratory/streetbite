import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:streetbite/data/models/user_model.dart';

class AuthRepository {
  final SupabaseClient _supabaseClient;

  AuthRepository({SupabaseClient? supabaseClient})
      : _supabaseClient = supabaseClient ?? Supabase.instance.client;

  Stream<AuthState> get authStateChanges => _supabaseClient.auth.onAuthStateChange;

  User? get currentUser => _supabaseClient.auth.currentUser;

  Future<UserModel?> getCurrentUserDetails() async {
    final user = _supabaseClient.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await _supabaseClient
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data == null) {
         // If user record doesn't exist in public.users, we might return a basic UserModel from auth data
         return UserModel(id: user.id, email: user.email ?? '');
      }

      return UserModel.fromJson(data);
    } catch (e) {
      // Handle error or return basic user model
       return UserModel(id: user.id, email: user.email ?? '');
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _supabaseClient.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signUp({required String email, required String password}) async {
    final response = await _supabaseClient.auth.signUp(email: email, password: password);
    // Ideally trigger a cloud function or insert into public.users here if not handled by triggers
    if (response.user != null) {
        // create user profile if needed, though usually better handled by triggers on the DB side
    }
  }

  Future<void> signOut() async {
    await _supabaseClient.auth.signOut();
  }
}
