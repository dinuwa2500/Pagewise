import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../../../core/utils/file_utils.dart';
import '../../../../core/utils/thumbnail_generator.dart';
import '../../data/models/book_model.dart';
import '../../data/repositories/book_repository.dart';

class LibraryState {
  final List<BookModel> books;
  final bool isImporting;
  final String? errorMessage;
  final String searchQuery;

  const LibraryState({
    this.books = const [],
    this.isImporting = false,
    this.errorMessage,
    this.searchQuery = '',
  });

  List<BookModel> get filteredBooks {
    if (searchQuery.trim().isEmpty) return books;
    final query = searchQuery.toLowerCase();
    return books.where((book) => book.title.toLowerCase().contains(query)).toList();
  }

  LibraryState copyWith({
    List<BookModel>? books,
    bool? isImporting,
    String? errorMessage,
    bool clearError = false,
    String? searchQuery,
  }) {
    return LibraryState(
      books: books ?? this.books,
      isImporting: isImporting ?? this.isImporting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

final libraryControllerProvider = NotifierProvider<LibraryController, LibraryState>(() {
  return LibraryController();
});

class LibraryController extends Notifier<LibraryState> {
  late final BookRepository _repository;

  @override
  LibraryState build() {
    _repository = ref.read(bookRepositoryProvider);
    return LibraryState(books: _repository.getAllBooks());
  }

  void refreshBooks() {
    state = state.copyWith(books: _repository.getAllBooks());
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Opens the system file picker to select and import one or more PDF books.
  Future<bool> importBook() async {
    state = state.copyWith(isImporting: true, clearError: true);
    try {
      final files = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (files.isEmpty) {
        state = state.copyWith(isImporting: false);
        return false;
      }

      final booksDir = await FileUtils.getBooksDirectory();
      final coversDir = await FileUtils.getCoversDirectory();
      const uuidGen = Uuid();

      for (final pickedFile in files) {
        final originalPath = pickedFile.path;
        if (originalPath == null) continue;

        final bookId = uuidGen.v4();
        final targetPdfPath = p.join(booksDir.path, '$bookId.pdf');

        // Copy file into app documents to ensure persistence
        await File(originalPath).copy(targetPdfPath);

        // Extract metadata
        final title = FileUtils.extractTitle(pickedFile.name);
        final fileSizeBytes = await File(originalPath).length();
        final totalPages = await ThumbnailGenerator.getPageCount(targetPdfPath);

        // Generate cover thumbnail
        final coverPath = p.join(coversDir.path, '$bookId.png');
        final coverSuccess = await ThumbnailGenerator.generateCoverThumbnail(
          pdfPath: targetPdfPath,
          destinationPath: coverPath,
        );

        final newBook = BookModel(
          id: bookId,
          title: title,
          filePath: targetPdfPath,
          coverPath: coverSuccess ? coverPath : null,
          totalPages: totalPages > 0 ? totalPages : 1,
          lastReadPage: 1,
          lastOpenedAt: DateTime.now(),
          createdAt: DateTime.now(),
          fileSizeBytes: fileSizeBytes,
        );

        await _repository.saveBook(newBook);
      }

      state = state.copyWith(
        books: _repository.getAllBooks(),
        isImporting: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isImporting: false,
        errorMessage: 'Failed to import PDF: $e',
      );
      return false;
    }
  }

  /// Updates last read page for a book.
  Future<void> updateProgress(String bookId, int pageNumber) async {
    await _repository.updateLastReadPage(bookId, pageNumber);
    refreshBooks();
  }

  /// Deletes a book and its associated files.
  Future<void> deleteBook(String bookId) async {
    await _repository.deleteBook(bookId);
    refreshBooks();
  }

  /// Renames a book.
  Future<void> renameBook(String bookId, String newTitle) async {
    await _repository.updateBookTitle(bookId, newTitle);
    refreshBooks();
  }
}
