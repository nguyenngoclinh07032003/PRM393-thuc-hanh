import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/book.dart';

// ─────────────────────────────────────────────
// LAB 9.1 & 9.2 – STORAGE SERVICE
// ─────────────────────────────────────────────

class BookStorageService {
  static const String _fileName = 'books_local.json';

  // ── LAB 9.1: Load từ assets ──────────────────────────────

  /// Đọc JSON từ assets (embedded file)
  Future<List<Book>> loadBooksFromAssets() async {
    try {
      // Dùng rootBundle để load file từ assets
      final String response =
          await rootBundle.loadString('assets/data/books.json');

      // Decode JSON string thành List
      final List<dynamic> data = json.decode(response);

      // Parse thành List<Book>
      return data.map((item) => Book.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to load books from assets: $e');
    }
  }

  // ── LAB 9.2: Save & Load từ device storage ────────────────

  /// Lấy đường dẫn file JSON local
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  /// Lấy File object
  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/$_fileName');
  }

  /// Đọc books từ local file (nếu có)
  /// Nếu không có → return empty list
  Future<List<Book>> loadBooksFromLocal() async {
    try {
      final file = await _localFile;

      // Kiểm tra file có tồn tại không
      if (!await file.exists()) {
        return [];
      }

      // Đọc nội dung file
      final contents = await file.readAsString();

      // Decode JSON
      final List<dynamic> data = json.decode(contents);

      return data.map((item) => Book.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to load books from local: $e');
    }
  }

  /// Lưu books xuống local file
  Future<void> saveBooksToLocal(List<Book> books) async {
    try {
      final file = await _localFile;

      // Convert List<Book> → List<Map>
      final List<Map<String, dynamic>> jsonData =
          books.map((book) => book.toJson()).toList();

      // Encode thành JSON string (pretty print)
      final String jsonString =
          const JsonEncoder.withIndent('  ').convert(jsonData);

      // Ghi xuống file
      await file.writeAsString(jsonString);
    } catch (e) {
      throw Exception('Failed to save books: $e');
    }
  }

  /// Xóa file local (dùng để reset)
  Future<void> deleteLocalFile() async {
    try {
      final file = await _localFile;
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  // ── LAB 9.3: CRUD operations ──────────────────────────────

  /// Thêm book mới và auto-save
  Future<void> addBook(List<Book> books, Book newBook) async {
    // Tự động generate ID mới
    final int newId =
        books.isEmpty ? 1 : books.map((b) => b.id).reduce((a, b) => a > b ? a : b) + 1;

    final bookWithId = newBook.copyWith(id: newId);
    books.add(bookWithId);

    await saveBooksToLocal(books);
  }

  /// Update book và auto-save
  Future<void> updateBook(List<Book> books, Book updatedBook) async {
    final index = books.indexWhere((b) => b.id == updatedBook.id);
    if (index != -1) {
      books[index] = updatedBook;
      await saveBooksToLocal(books);
    }
  }

  /// Delete book và auto-save
  Future<void> deleteBook(List<Book> books, int bookId) async {
    books.removeWhere((b) => b.id == bookId);
    await saveBooksToLocal(books);
  }
}
