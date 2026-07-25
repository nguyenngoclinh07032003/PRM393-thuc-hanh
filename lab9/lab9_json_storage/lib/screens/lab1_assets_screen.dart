import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_storage_service.dart';

// ─────────────────────────────────────────────
// LAB 9.1 – Read JSON From Assets
// ─────────────────────────────────────────────

class Lab1AssetsScreen extends StatefulWidget {
  const Lab1AssetsScreen({super.key});

  @override
  State<Lab1AssetsScreen> createState() => _Lab1AssetsScreenState();
}

class _Lab1AssetsScreenState extends State<Lab1AssetsScreen> {
  final BookStorageService _storage = BookStorageService();
  List<Book> _books = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  /// Load JSON từ assets
  Future<void> _loadBooks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final books = await _storage.loadBooksFromAssets();
      setState(() {
        _books = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 9.1 – Read From Assets'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading books from assets...'),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadBooks,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_books.isEmpty) {
      return const Center(child: Text('No books found'));
    }

    // Hiển thị danh sách books
    return Column(
      children: [
        // Header thông tin
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.indigo.shade50,
          child: Row(
            children: [
              const Icon(Icons.book, color: Colors.indigo),
              const SizedBox(width: 12),
              Text(
                '${_books.length} books loaded from assets',
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ],
          ),
        ),

        // ListView
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _books.length,
            itemBuilder: (context, index) {
              final book = _books[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      '${book.id}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.indigo),
                    ),
                  ),
                  title: Text(book.title,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${book.author} • ${book.year}\n${book.genre}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  isThreeLine: true,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
