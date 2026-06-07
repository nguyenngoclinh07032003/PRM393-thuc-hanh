import 'package:flutter/material.dart';
import '../models/movie.dart';

class DetailScreen extends StatefulWidget {
  // Movie object được truyền từ HomeScreen qua Navigator.push
  final Movie movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  // Optional Enhancement: Favorite toggle state
  bool _isFavorite = false;

  // Rating state (0 = chưa rate)
  int _userRating = 0;

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      // AppBar với tên phim và nút back
      appBar: AppBar(
        title: Text(movie.title),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HERO BANNER: Stack + Image.network + gradient ──
            _buildHeroBanner(movie),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── GENRES: Wrap + Chip ──
                  _buildGenreChips(movie.genres),

                  const SizedBox(height: 16),

                  // ── OVERVIEW TEXT ──
                  _buildOverview(movie.overview),

                  const SizedBox(height: 20),

                  // ── ACTION BUTTONS: Favorite / Rate / Share ──
                  _buildActionButtons(context),

                  const SizedBox(height: 24),

                  // ── TRAILERS LIST ──
                  _buildTrailerList(movie.trailers),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hero Banner với gradient overlay
  Widget _buildHeroBanner(Movie movie) {
    return Stack(
      children: [
        // Ảnh poster full width
        Image.network(
          movie.posterUrl,
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 250,
            color: Colors.grey.shade800,
            child: const Center(
              child: Icon(Icons.movie, size: 80, color: Colors.white54),
            ),
          ),
        ),
        // Gradient overlay từ trong suốt → đen ở phía dưới
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.85),
                ],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
        ),
        // Tiêu đề phim nằm trên gradient
        Positioned(
          bottom: 16,
          left: 16,
          right: 16,
          child: Text(
            movie.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(blurRadius: 4, color: Colors.black)],
            ),
          ),
        ),
      ],
    );
  }

  // Genres hiển thị dạng Chip trong Wrap
  Widget _buildGenreChips(List<String> genres) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: genres
          .map((genre) => Chip(
                label: Text(genre, style: const TextStyle(fontSize: 12)),
                backgroundColor: Colors.grey.shade200,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ))
          .toList(),
    );
  }

  // Overview text với padding
  Widget _buildOverview(String overview) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          overview,
          style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
        ),
      ],
    );
  }

  // Row chứa 3 IconButton: Favorite, Rate, Share
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Favorite toggle — cập nhật state bằng setState()
        _ActionButton(
          icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
          label: 'Favorite',
          color: _isFavorite ? Colors.red : Colors.grey,
          onTap: () {
            setState(() => _isFavorite = !_isFavorite);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(_isFavorite ? 'Added to favorites' : 'Removed from favorites'),
                duration: const Duration(seconds: 1),
              ),
            );
          },
        ),

        // Rate button — hiển thị dialog rating
        _ActionButton(
          icon: _userRating > 0 ? Icons.star : Icons.star_border,
          label: 'Rate',
          color: _userRating > 0 ? Colors.amber : Colors.grey,
          onTap: () => _showRatingDialog(context),
        ),

        // Share button
        _ActionButton(
          icon: Icons.share,
          label: 'Share',
          color: Colors.grey,
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Share link copied!'),
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
      ],
    );
  }

  // Dialog cho phép user chọn rating từ 1-5
  void _showRatingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rate this movie'),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (i) {
            return IconButton(
              icon: Icon(
                i < _userRating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 32,
              ),
              onPressed: () {
                setState(() => _userRating = i + 1);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('You rated ${i + 1} stars'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }

  // Danh sách trailer dùng ListView.builder
  Widget _buildTrailerList(List<Trailer> trailers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Trailers',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ListView.builder(
          // shrinkWrap để ListView hoạt động trong Column
          shrinkWrap: true,
          // Tắt scroll riêng của ListView (dùng scroll của SingleChildScrollView ngoài)
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trailers.length,
          itemBuilder: (context, index) {
            final trailer = trailers[index];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(Icons.play_arrow, color: Colors.white, size: 20),
              ),
              title: Text(trailer.name),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Playing: ${trailer.name}'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}

// Widget con tái sử dụng cho action button (icon + label)
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}
