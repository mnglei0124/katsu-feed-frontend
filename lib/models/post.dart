import 'user.dart';

class Post {
  final String id;
  final String userId;
  final User? author;
  final String title;
  final String content;
  final DateTime createdAt;
  final int likes;
  final int commentsCount;

  Post({
    required this.id,
    required this.userId,
    this.author,
    required this.title,
    required this.content,
    required this.createdAt,
    this.likes = 0,
    this.commentsCount = 0,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['user_id'],
      author: json['author'] != null ? User.fromJson(json['author']) : null,
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['created_at']),
      likes: json['likes'] ?? 0,
      commentsCount: json['comments_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'author': author?.toJson(),
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'likes': likes,
      'comments_count': commentsCount,
    };
  }
}
