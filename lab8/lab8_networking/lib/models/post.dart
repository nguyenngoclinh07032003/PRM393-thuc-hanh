// ─────────────────────────────────────────────
// LAB 8.2 – MODEL CLASS
// ─────────────────────────────────────────────

/// Model đại diện cho một post từ JSONPlaceholder API
/// Endpoint: https://jsonplaceholder.typicode.com/posts
class Post {
  final int id;
  final int userId;
  final String title;
  final String body;

  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Factory constructor để parse JSON thành Post object
  /// Dùng dart:convert (json.decode trả về Map<String, dynamic>)
  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int,
      userId: json['userId'] as int,
      title: json['title'] as String,
      body: json['body'] as String,
    );
  }

  /// Chuyển Post object thành Map để gửi POST request
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
    };
  }
}
