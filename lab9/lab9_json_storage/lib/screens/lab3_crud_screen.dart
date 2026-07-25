import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_storage_service.dart';

// ─────────────────────────────────────────────
// LAB 9.3 – JSON CRUD + Search Mini Database
// ─────────────────────────────────────────────

class Lab3CRUDScreen extends StatefulWidget {
  const Lab3CRUDScreen({super.key});

  @override
  State<Lab3CRUDScreen> createState() => _Lab3CRUDScreenState();
}

class _Lab3CRUDScreenState extends State<Lab3CRUDScreen> {
  final BookStorageService _storage = BookStorageService();
  final _searchController = TextEditingController();

  List<Book> _allBooks = [];
  List<Book> _filteredBooks = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    setState(() => _isLoading = true);
    try {
      final books = await _storage.loadBooksFromLocal();
      setState(() {
        _allBooks = books;
        _filteredBooks = books;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  /// Filter books theo search query
  void _filterBooks(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredBooks = _allBooks;
      } else {
        _filteredBooks = _allBooks
            .where((b) =>
                b.title.toLowerCase().contains(query.toLowerCase()) ||
                b.author.toLowerCase().contains(query.toLowerCase()) ||
                b.genre.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  /// Dialog thêm/edit book
  Future<void> _showBookDialog({Book? book}) async {
    final isEdit = book != null;
    final titleCtrl = TextEditingController(text: book?.title ?? '');
    final authorCtrl = TextEditingController(text: book?.author ?? '');
    final yearCtrl = TextEditingController(text: book?.year.toString() ?? '');
    final genreCtrl = TextEditingController(text: book?.genre ?? '');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit Book' : 'Add New Book'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: authorCtrl,
                  decoration: const InputDecoration(labelText: 'Author'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: yearCtrl,
                  decoration: const InputDecoration(labelText: 'Year'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v == null ||
                          v.trim().isEmpty ||
                          int.tryParse(v) == null
                      ? 'Invalid year'
                      : null,
                ),
                TextFormField(
                  controller: genreCtrl,
                  decoration: const InputDecoration(labelText: 'Genre'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, true);
              }
            },
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );

    if (result == true) {
      final newBook = Book(
        id: book?.id ?? 0,
        title: titleCtrl.text.trim(),
        author: authorCtrl.text.trim(),
        year: int.parse(yearCtrl.text.trim()),
        genre: genreCtrl.text.trim(),
      );

      if (isEdit) {
        await _storage.updateBook(_allBooks, newBook);
      } else {
        await _storage.addBook(_allBooks, newBook);
      }

      await _loadBooks();
      _filterBooks(_searchController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit ? 'Book updated!' : 'Book added!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  /// Delete book với confirm dialog
  Future<void> _deleteBook(Book book) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Book?'),
        content: Text('Are you sure you want to delete "${book.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _storage.deleteBook(_allBooks, book.id);
      await _loadBooks();
      _filterBooks(_searchController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Book deleted'), backgroundColor: Colors.orange),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 9.3 – CRUD + Search'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _filterBooks,
              decoration: InputDecoration(
                hintText: 'Search by title, author, or genre...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterBooks('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),

          // Result count
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    '${_filteredBooks.length} of ${_allBooks.length} books',
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          // Books list
          Expanded(child: _buildBooksList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBookDialog(),
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildBooksList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_filteredBooks.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off,
                size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              _searchController.text.isEmpty
                  ? 'No books yet. Tap + to add!'
                  : 'No books match your search',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
      itemCount: _filteredBooks.length,
      itemBuilder: (context, index) {
        final book = _filteredBooks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.deepPurple.shade100,
              child: Text(
                '${book.id}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.deepPurple),
              ),
            ),
            title: Text(book.title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '${book.author} • ${book.year}\n${book.genre}',
              style: const TextStyle(fontSize: 12),
            ),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  onPressed: () => _showBookDialog(book: book),
                  color: Colors.blue,
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 20),
                  onPressed: () => _deleteBook(book),
                  color: Colors.red,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
