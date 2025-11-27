import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/env_key.dart';

final supabaseProvider = Provider((ref) => Supabase.instance.client);

final authServiceProvider = Provider((ref) => AuthService(ref.read(supabaseProvider)));

class AuthService {
  final SupabaseClient _supabase;
  final String _backendBaseUrl = dotenv.env[EnvKey.backendUrl.value]! + '/auth';

  AuthService(this._supabase);

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendBaseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final accessToken = data['access_token'];
        if (accessToken != null) {
          // Establish Supabase session with the JWT obtained from NestJS
          await _supabase.auth.setSession(accessToken);
        }
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to login');
      }
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendBaseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': email, 'password': password, 'username': username}),
      );

      if (response.statusCode == 201) {
        // Assuming NestJS register returns user data, and a JWT might be part of it
        // If JWT is returned, use setSession as in signInWithEmail
        // For now, just indicate success
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to sign up');
      }
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  Future<void> signInWithGoogle() async {
    // TODO: Implement Google Sign-In with NestJS backend
    throw UnimplementedError();
  }

  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
