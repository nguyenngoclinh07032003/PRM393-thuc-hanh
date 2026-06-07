import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// ENTRY POINT
// ─────────────────────────────────────────────
void main() {
  runApp(const ResponsiveMovieApp());
}

// ─────────────────────────────────────────────
// STEP 2 – DATA MODEL
// ─────────────────────────────────────────────

/// Model đại diện cho một bộ phim
class Movie {
  final String title;
  final int year;
  final List<String> genres;
  final String posterUrl;
  final double rating;

  const Movie({
    required this.title,
    required this.year,
    required this.genres,
    required this.posterUrl,
    required this.rating,
  });
}

/// Dữ liệu mẫu tĩnh – không dùng API
const List<Movie> allMovies = [
  Movie(
    title: 'Dune: Part Two',
    year: 2024,
    genres: ['Action', 'Sci-Fi', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/dune2/300/450',
    rating: 8.6,
  ),
  Movie(
    title: 'Deadpool & Wolverine',
    year: 2024,
    genres: ['Action', 'Comedy'],
    posterUrl: 'https://picsum.photos/seed/deadpool/300/450',
    rating: 8.3,
  ),
  Movie(
    title: 'Oppenheimer',
    year: 2023,
    genres: ['Drama', 'History'],
    posterUrl: 'https://picsum.photos/seed/oppenheimer/300/450',
    rating: 8.9,
  ),
  Movie(
    title: 'Inside Out 2',
    year: 2024,
    genres: ['Animation', 'Comedy'],
    posterUrl: 'https://picsum.photos/seed/insideout2/300/450',
    rating: 7.8,
  ),
  Movie(
    title: 'Civil War',
    year: 2024,
    genres: ['Action', 'Drama'],
    posterUrl: 'https://picsum.photos/seed/civilwar/300/450',
    rating: 7.5,
  ),
  Movie(
    title: 'Alien: Romulus',
    year: 2024,
    genres: ['Sci-Fi', 'Horror'],
    posterUrl: 'https://picsum.photos/seed/alienromulus/300/450',
    rating: 7.3,
  ),
];

// ─────────────────────────────────────────────
// STEP 3 – ROOT APP
// ─────────────────────────────────────────────

/// Root MaterialApp widget
class ResponsiveMovieApp extends StatelessWidget {
  const ResponsiveMovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 6 – Responsive Movie Browser',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const GenreScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// STEP 3-8 – GENRE SCREEN (StatefulWidget)
// ─────────────────────────────────────────────

/// Màn hình chính – responsive genre browsing screen
class GenreScreen extends StatefulWidget {
  const GenreScreen({super.key});

  @override
  State<GenreScreen> createState() => _GenreScreenState();
}

class _GenreScreenState extends State<GenreScreen> {
  // STEP 4 – Search state
  String _searchQuery = '';

  // STEP 5 – Genre chips
  final List<String> _allGenres = [
    'Action', 'Drama', 'Comedy', 'Sci-Fi',
    'Horror', 'Animation', 'History',
  ];
  final Set<String> _selectedGenres = {};

  // STEP 6 – Sort state
  String _selectedSort = 'A–Z';
  final List<String> _sortOptions = ['A–Z', 'Z–A', 'Year', 'Rating'];

  // ── STEP 7: Compute filtered + sorted list ──
  List<Movie> get _visibleMovies {
    // 1. Filter by search query (case-insensitive)
    Iterable<Movie> result = allMovies.where((m) =>
        m.title.toLowerCase().contains(_searchQuery.toLowerCase()));

    // 2. Filter by selected genres (nếu có genre nào được chọn)
    if (_selectedGenres.isNotEmpty) {
      result = result.where(
          (m) => m.genres.any((g) => _selectedGenres.contains(g)));
    }

    // 3. Sort theo lựa chọn
    final list = result.toList();
    switch (_selectedSort) {
      case 'A–Z':
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'Z–A':
        list.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'Year':
        list.sort((a, b) => b.year.compareTo(a.year));
        break;
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    // Đọc screen width bằng MediaQuery
    final screenWidth = MediaQuery.of(context).size.width;
    final movies = _visibleMovies;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      // SafeArea tránh notch / camera cutout
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // ── LAB 6.1: Hero Heading ──
              _buildHeading(screenWidth),

              const SizedBox(height: 16),

              // ── LAB 6.2: Search Bar ──
              _buildSearchBar(),

              const SizedBox(height: 12),

              // ── LAB 6.2: Genre Chips ──
              _buildGenreChips(),

              const SizedBox(height: 12),

              // ── LAB 6.2: Sort Bar ──
              _buildSortBar(movies.length),

              const SizedBox(height: 8),

              // ── LAB 6.3: Responsive Movie List ──
              Expanded(
                child: movies.isEmpty
                    ? _buildEmptyState()
                    : _buildResponsiveMovieList(movies),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // LAB 6.1 – Hero Heading
  // ─────────────────────────────────────────────
  Widget _buildHeading(double screenWidth) {
    // Dùng MediaQuery để điều chỉnh font size theo màn hình
    final titleSize = screenWidth >= 800 ? 32.0 : 24.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Find a Movie',
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${allMovies.length} movies available',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // LAB 6.2 – Search Bar (STEP 4)
  // ─────────────────────────────────────────────
  Widget _buildSearchBar() {
    return TextField(
      onChanged: (value) {
        // Cập nhật search query, trigger rebuild
        setState(() => _searchQuery = value);
      },
      decoration: InputDecoration(
        hintText: 'Search by title or keyword...',
        prefixIcon: const Icon(Icons.search),
        // Hiện nút clear khi có text
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _searchQuery = ''),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────
  // LAB 6.2 – Genre Chips (STEP 5)
  // ─────────────────────────────────────────────
  Widget _buildGenreChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Genres',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            // Optional: badge số genre đang chọn
            if (_selectedGenres.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.deepOrange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_selectedGenres.length}',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              // Optional: Clear filters button
              GestureDetector(
                onTap: () => setState(() => _selectedGenres.clear()),
                child: const Text(
                  'Clear',
                  style: TextStyle(
                      color: Colors.deepOrange,
                      fontSize: 12,
                      fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        // Wrap tự động xuống dòng khi hết chỗ — responsive tự nhiên
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: _allGenres.map((genre) {
            final isSelected = _selectedGenres.contains(genre);
            return FilterChip(
              label: Text(genre),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  // Toggle genre selection
                  if (selected) {
                    _selectedGenres.add(genre);
                  } else {
                    _selectedGenres.remove(genre);
                  }
                });
              },
              selectedColor: Colors.deepOrange.withOpacity(0.2),
              checkmarkColor: Colors.deepOrange,
              labelStyle: TextStyle(
                color: isSelected ? Colors.deepOrange : Colors.black87,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              backgroundColor: Colors.white,
              side: BorderSide(
                color:
                    isSelected ? Colors.deepOrange : Colors.grey.shade300,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // LAB 6.2 – Sort Bar (STEP 6)
  // ─────────────────────────────────────────────
  Widget _buildSortBar(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Số phim đang hiển thị
        Text(
          '$count result${count != 1 ? 's' : ''}',
          style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500),
        ),
        // Dropdown sort
        Row(
          children: [
            const Icon(Icons.sort, size: 16, color: Colors.grey),
            const SizedBox(width: 4),
            DropdownButton<String>(
              value: _selectedSort,
              underline: const SizedBox.shrink(),
              isDense: true,
              items: _sortOptions
                  .map((opt) => DropdownMenuItem(
                        value: opt,
                        child: Text(opt,
                            style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedSort = value);
              },
            ),
          ],
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────
  // LAB 6.3 – Responsive Movie List (STEP 8)
  // ─────────────────────────────────────────────
  Widget _buildResponsiveMovieList(List<Movie> movies) {
    // LayoutBuilder đọc available width để quyết định layout
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;

        if (isWide) {
          // Tablet / Web: 2 cột GridView
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3.2,
            ),
            itemCount: movies.length,
            itemBuilder: (context, index) =>
                _MovieCard(movie: movies[index], isWide: true),
          );
        } else {
          // Phone: single column ListView
          return ListView.builder(
            itemCount: movies.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MovieCard(movie: movies[index], isWide: false),
            ),
          );
        }
      },
    );
  }

  // Empty state khi không có kết quả
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'No movies found',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 6),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// MOVIE CARD WIDGET
// ─────────────────────────────────────────────

/// Card hiển thị thông tin một bộ phim
/// isWide: true khi hiển thị trên tablet/web (2 cột)
class _MovieCard extends StatelessWidget {
  final Movie movie;
  final bool isWide;

  const _MovieCard({required this.movie, required this.isWide});

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder bên trong card để điều chỉnh poster size
    return LayoutBuilder(
      builder: (context, constraints) {
        // Poster rộng hơn trên tablet
        final posterWidth = isWide ? 80.0 : 72.0;
        final posterHeight = isWide ? 100.0 : 88.0;

        return Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                // Poster image
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    movie.posterUrl,
                    width: posterWidth,
                    height: posterHeight,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: posterWidth,
                      height: posterHeight,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.movie,
                          color: Colors.grey, size: 32),
                    ),
                  ),
                ),
                const SizedBox(width: 14),

                // Thông tin phim
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Tên phim
                      Text(
                        movie.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      // Năm
                      Text(
                        '${movie.year}',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      // Genres dạng Wrap + Chip nhỏ
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: movie.genres
                            .map((g) => Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.deepOrange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    g,
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.deepOrange),
                                  ),
                                ))
                            .toList(),
                      ),
                      const SizedBox(height: 6),
                      // Rating — Optional Enhancement
                      Row(
                        children: [
                          const Icon(Icons.star,
                              color: Colors.amber, size: 14),
                          const SizedBox(width: 3),
                          Text(
                            movie.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
