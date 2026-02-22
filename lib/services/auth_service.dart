import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _db = Supabase.instance.client;

  User? get currentUser => _db.auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    await _db.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signUp({required String email, required String password}) async {
    await _db.auth.signUp(email: email.trim(), password: password);
  }

  Future<void> signOut() async {
    await _db.auth.signOut();
  }
}
