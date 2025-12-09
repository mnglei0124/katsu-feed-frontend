import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/post.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import './auth_service.dart'; // Import auth_service.dart to access supabaseProvider
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/env_key.dart';

final postServiceProvider = Provider((ref) => PostService(ref));

class PostService {
  final Ref _ref;
  final String _baseUrl = dotenv.env[EnvKey.backendUrl.value]! + '/posts';

  PostService(this._ref);

  SupabaseClient get _supabase => _ref.read(supabaseProvider);

  Future<Map<String, String>> _getAuthHeaders() async {
    final accessToken = _supabase.auth.currentSession?.accessToken;
    return {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  Future<List<Post>> fetchPosts() async {
    final headers = await _getAuthHeaders();
    final response = await http.get(Uri.parse(_baseUrl), headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Post.fromJson(json)).toList();
    } else {
      print('Failed to load posts. Status: ${response.statusCode}, Body: ${response.body}');
      throw Exception('Failed to load posts: ${response.statusCode} ${response.body}');
    }
  }

  Future<Post> createPost(Post post) async {
    final headers = await _getAuthHeaders();
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: headers,
      body: json.encode(post.toJson()),
    );

    if (response.statusCode == 201) {
      return Post.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create post');
    }
  }

  Future<List<Post>> fetchPostsByUserId(String userId) async {
    final headers = await _getAuthHeaders();
    final response = await http.get(
      Uri.parse(
        dotenv.env[EnvKey.backendUrl.value]! + '/users/$userId/posts',
      ), // Assuming this endpoint in NestJS
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Post.fromJson(json)).toList();
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to load user posts');
    }
  }

  // TODO: Implement update and delete post methods
}
