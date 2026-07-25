import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_storage_service.dart';

// ─────────────────────────────────────────────
// LAB 9.2 – Save & Load JSON From Device Storage
// ─────────────────────────────────────────────

class Lab2LocalStorageScreen extends StatefulWidget {
  const Lab2LocalStorageScreen({super.key});

  @override
  State<Lab2LocalStorageScreen> createState() => _Lab2LocalStorageScreenState();
}

class _Lab2LocalStorageScreenState extends State<Lab2LocalStorageScreen> {
  final BookStorageService _storage = BookStorageService();
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _yearController = TextEditingController();
  final _genreController = TextEditingController();

  List<Book> _books = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _yearController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  /// Load từ local storage
  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    try {
      final books = await _storage.loadBooksFromLocal();
      setState(() {
        _books = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading: $e')),
        );
      }
    }
  }

  /// Thêm book mới
  Future<void> _addBook() async {
    if (!_formKey.currentState!.validate()) return;

    final newBook = Book(
      id: 0, // sẽ được auto-generate trong service
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      genre: _genreController.text.trim(),
    );

    await _storage.addBook(_books, newBook);

    // Clear form
    _titleController.clear();
    _authorController.clear();
    _yearController.clear();
    _genreController.clear();

    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Book added & saved!'),
            backgroundColor: Colors.green),
      );
    }
  }

  /// Reset toàn bộ local data
  Future<void> _resetData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Data?'),
        content: const Text(
            'This will delete all local books. Are you sure?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _storage.deleteLocalFile();
      await _loadBooks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local data reset')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 9.2 – Local Storage'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBooks,
            tooltip: 'Reload',
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _resetData,
            tooltip: 'Reset Data',
          ),
        ],
      ),
      body: Column(
        children: [
          // Form thêm book
          _buildAddForm(),

          // Danh sách books
          Expanded(child: _buildBooksList()),
        ],
      ),
    );
  }

  Widget _buildAddForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.teal.shade50,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Add New Book',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _authorController,
              decoration: const InputDecoration(
                labelText: 'Author',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _yearController,
                    decoration: const InputDecoration(
                      labelText: 'Year',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null ||
                            v.trim().isEmpty ||
                            int.tryParse(v) == null
                        ? 'Invalid year'
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _genreController,
                    decoration: const InputDecoration(
                      labelText: 'Genre',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _addBook,
              icon: const Icon(Icons.add),
              label: const Text('Add & Save'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBooksList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_books.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.book_outlined, size: 64, color: Colors.grey),
            SizedBox(height: 12),
            Text('No books yet. Add one above!'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal.shade100,
              child: Text('${book.id}'),
            ),
            title: Text(book.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${book.author} • ${book.year} • ${book.genre}',
                style: const TextStyle(fontSize: 12)),
          ),
        );
      },
    );
  }
}
