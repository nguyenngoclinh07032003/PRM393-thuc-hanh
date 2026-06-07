import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import 'post_detail_screen.dart';
import 'create_post_screen.dart';

// ─────────────────────────────────────────────
// LAB 8.2 & 8.3 – POST LIST SCREEN
// ─────────────────────────────────────────────

/// Màn hình danh sách posts – dùng FutureBuilder để hiển thị async data
class PostListScreen extends StatefulWidget {
  const PostListScreen({super.key});

  @override
  State<PostListScreen> createState() => _PostListScreenState();
}

class _PostListScreenState extends State<PostListScreen> {
  final ApiService _apiService = ApiService();

  // Future được khởi tạo một lần và tái dùng khi refresh
  late Future<List<Post>> _postsFuture;

  @override
  void initState() {
    super.initState();
    _postsFuture = _apiService.fetchPosts();
  }

  /// Retry: tạo lại Future khi người dùng nhấn nút thử lại
  void _retry() {
    setState(() {
      _postsFuture = _apiService.fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        centerTitle: false,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // Nút navigate sang Create Post screen (Optional POST)
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create new post',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CreatePostScreen()),
              );
            },
          ),
        ],
      ),

      // Pull-to-refresh (Optional Enhancement)
      body: RefreshIndicator(
        onRefresh: () async => _retry(),
        // LAB 8.2 & 8.3 – FutureBuilder xử lý 3 trạng thái:
        // waiting → loading / hasError → error / hasData → list
        child: FutureBuilder<List<Post>>(
          future: _postsFuture,
          builder: (context, snapshot) {
            // ── LOADING STATE ──
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingWidget();
            }

            // ── ERROR STATE ──
            if (snapshot.hasError) {
              return _ErrorWidget(
                message: snapshot.error.toString(),
                onRetry: _retry,
              );
            }

            // ── DATA STATE ──
            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              final posts = snapshot.data!;
              return _PostListView(posts: posts, apiService: _apiService);
            }

            // ── EMPTY STATE ──
            return const Center(child: Text('No posts found.'));
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LAB 8.3 – LOADING WIDGET
// ─────────────────────────────────────────────
class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading posts...', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// LAB 8.3 – ERROR WIDGET
// ─────────────────────────────────────────────
class _ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 72, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Something went wrong',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message.replaceAll('Exception: ', ''),
              style:
                  const TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Retry button
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// POST LIST VIEW – ListView.builder
// ─────────────────────────────────────────────
class _PostListView extends StatelessWidget {
  final List<Post> posts;
  final ApiService apiService;

  const _PostListView({required this.posts, required this.apiService});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return _PostCard(post: post);
      },
    );
  }
}

// ─────────────────────────────────────────────
// POST CARD WIDGET
// ─────────────────────────────────────────────
class _PostCard extends StatelessWidget {
  final Post post;

  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        // Optional – navigate sang detail screen
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostDetailScreen(post: post),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ID badge
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '#${post.id}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo.shade700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      post.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Body preview
                    Text(
                      post.body,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.grey),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
