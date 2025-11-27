import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/user.dart' as local_user;
import 'package:supabase_flutter/supabase_flutter.dart';
import './auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/env_key.dart';

final userServiceProvider = Provider((ref) => UserService(ref));

class UserService {
  final Ref _ref;
  final String _baseUrl = dotenv.env[EnvKey.backendUrl.value]! + '/users';

  UserService(this._ref);

  SupabaseClient get _supabase => _ref.read(supabaseProvider);

  Future<Map<String, String>> _getAuthHeaders() async {
    final accessToken = _supabase.auth.currentSession?.accessToken;
    return {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  Future<local_user.User> fetchUserProfile(String userId) async {
    final headers = await _getAuthHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/$userId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      return local_user.User.fromJson(data);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to load user profile');
    }
  }

  Future<local_user.User> updateProfile(
    String userId, {
    String? username,
    String? avatarUrl,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await http.patch(
      Uri.parse('$_baseUrl/$userId'),
      headers: headers,
      body: json.encode({
        if (username != null) 'username': username,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      }),
    );

    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      return local_user.User.fromJson(data);
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to update profile');
    }
  }

  // TODO: Implement follow/unfollow logic
}
