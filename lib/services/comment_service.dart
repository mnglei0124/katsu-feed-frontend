import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/comment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import './auth_service.dart'; // Import auth_service.dart to access supabaseProvider
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/env_key.dart';

final commentServiceProvider = Provider((ref) => CommentService(ref));

class CommentService {
  final Ref _ref;
  final String _baseUrl = dotenv.env[EnvKey.backendUrl.value]!;

  CommentService(this._ref);

  SupabaseClient get _supabase => _ref.read(supabaseProvider);

  Future<Map<String, String>> _getAuthHeaders() async {
    final accessToken = _supabase.auth.currentSession?.accessToken;
    return {
      'Content-Type': 'application/json',
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    };
  }

  Future<List<Comment>> fetchCommentsForPost(String postId) async {
    final headers = await _getAuthHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl/posts/$postId/comments'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Comment.fromJson(json)).toList();
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to load comments');
    }
  }

  Future<Comment> createComment(Comment comment) async {
    final headers = await _getAuthHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl/comments'),
      headers: headers,
      body: json.encode(comment.toJson()),
    );

    if (response.statusCode == 201) {
      return Comment.fromJson(json.decode(response.body));
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Failed to create comment');
    }
  }

  // TODO: Implement update and delete comment methods
}
