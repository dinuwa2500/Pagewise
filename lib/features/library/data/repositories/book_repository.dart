import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/book_model.dart';

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository();
});

class BookRepository {
  List<BookModel> getAllBooks() {
    final box = HiveService.booksBox;
    final books = box.values.toList();
    // Sort by lastOpenedAt descending (most recently read first)
    books.sort((a, b) => b.lastOpenedAt.compareTo(a.lastOpenedAt));
    return books;
  }

  BookModel? getBookById(String id) {
    final box = HiveService.booksBox;
    return box.get(id);
  }

  Future<void> saveBook(BookModel book) async {
    final box = HiveService.booksBox;
    await box.put(book.id, book);
  }

  Future<void> updateLastReadPage(String id, int pageNumber) async {
    final box = HiveService.booksBox;
    final book = box.get(id);
    if (book != null) {
      final updated = book.copyWith(
        lastReadPage: pageNumber,
        lastOpenedAt: DateTime.now(),
      );
      await box.put(id, updated);
    }
  }

  Future<void> updateBookTitle(String id, String newTitle) async {
    final box = HiveService.booksBox;
    final book = box.get(id);
    if (book != null) {
      final updated = book.copyWith(title: newTitle);
      await box.put(id, updated);
    }
  }

  Future<void> deleteBook(String id) async {
    final box = HiveService.booksBox;
    final book = box.get(id);
    if (book != null) {
      // Clean up files if they exist in app storage
      try {
        final pdfFile = File(book.filePath);
        if (await pdfFile.exists()) {
          await pdfFile.delete();
        }
        if (book.coverPath != null) {
          final coverFile = File(book.coverPath!);
          if (await coverFile.exists()) {
            await coverFile.delete();
          }
        }
      } catch (_) {
        // Ignore file cleanup errors
      }
      await box.delete(id);
    }
  }
}
