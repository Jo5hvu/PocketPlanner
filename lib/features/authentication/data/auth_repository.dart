import 'package:pocket_planner/core/config/app_environment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository();

  SupabaseClient get _client {
    if (!AppEnvironment.hasSupabaseConfig) {
      throw const AuthException(
        'Supabase is not configured. Add SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }
    return Supabase.instance.client;
  }

  Session? get currentSession =>
      AppEnvironment.hasSupabaseConfig ? _client.auth.currentSession : null;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) => _client.auth.signInWithPassword(email: email, password: password);

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) => _client.auth.signUp(
    email: email,
    password: password,
    data: {'full_name': fullName},
  );

  Future<void> sendPasswordReset(String email) =>
      _client.auth.resetPasswordForEmail(email);

  Future<void> resendVerification(String email) =>
      _client.auth.resend(type: OtpType.signup, email: email);

  Future<void> signOut() => _client.auth.signOut();
}
