import 'user.dart';

class Comment {
  final String id;
  final String postId;
  final String userId;
  final User? author;
  final String content;
  final DateTime createdAt;

  Comment({
    required this.id,
    required this.postId,
    required this.userId,
    this.author,
    required this.content,
    required this.createdAt,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'],
      postId: json['post_id'],
      userId: json['user_id'],
      author: json['author'] != null ? User.fromJson(json['author']) : null,
      content: json['content'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'post_id': postId,
      'user_id': userId,
      'author': author?.toJson(),
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
