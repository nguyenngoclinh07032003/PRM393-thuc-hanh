// ─────────────────────────────────────────────
// MODEL – Book
// ─────────────────────────────────────────────

class Book {
  int id;
  String title;
  String author;
  int year;
  String genre;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.genre,
  });

  /// Parse JSON object thành Book instance
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as int,
      title: json['title'] as String,
      author: json['author'] as String,
      year: json['year'] as int,
      genre: json['genre'] as String,
    );
  }

  /// Chuyển Book thành JSON object
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'year': year,
      'genre': genre,
    };
  }

  /// Copy with method cho immutable update
  Book copyWith({
    int? id,
    String? title,
    String? author,
    int? year,
    String? genre,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      year: year ?? this.year,
      genre: genre ?? this.genre,
    );
  }
}
