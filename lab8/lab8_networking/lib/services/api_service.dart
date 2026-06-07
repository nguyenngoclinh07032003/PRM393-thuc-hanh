import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post.dart';

// ─────────────────────────────────────────────
// LAB 8.4 – API SERVICE LAYER
// ─────────────────────────────────────────────

/// Service class tách biệt logic networking khỏi UI
/// Tuân theo Service Layer Pattern
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // http.Client được inject để dễ dàng mock trong test
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  // ── LAB 8.1 & 8.2 – GET all posts ──────────────────────────

  /// Fetch danh sách posts từ API
  /// Trả về List<Post> hoặc throw Exception nếu lỗi
  Future<List<Post>> fetchPosts() async {
    final uri = Uri.parse('$_baseUrl/posts');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10)); // Timeout 10 giây

      if (response.statusCode == 200) {
        // Decode JSON response thành List<dynamic>
        final List<dynamic> jsonList = json.decode(response.body);

        // Chuyển mỗi item thành Post object dùng factory fromJson()
        return jsonList.map((item) => Post.fromJson(item)).toList();
      } else {
        throw Exception(
            'Server error: ${response.statusCode} ${response.reasonPhrase}');
      }
    } on Exception catch (e) {
      // Re-throw với message rõ ràng hơn
      throw Exception('Failed to load posts: $e');
    }
  }

  // ── LAB 8.2 – GET single post by ID ────────────────────────

  /// Fetch chi tiết một post theo ID
  Future<Post> fetchPostById(int id) async {
    final uri = Uri.parse('$_baseUrl/posts/$id');

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception('Post not found: ${response.statusCode}');
    }
  }

  // ── Optional – POST: Tạo post mới ──────────────────────────

  /// Gửi POST request để tạo một post mới
  /// JSONPlaceholder sẽ trả về object có id = 101 (fake)
  Future<Post> createPost({
    required String title,
    required String body,
    int userId = 1,
  }) async {
    final uri = Uri.parse('$_baseUrl/posts');

    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: json.encode({
            'title': title,
            'body': body,
            'userId': userId,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 201) {
      return Post.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to create post: ${response.statusCode}');
    }
  }
}
