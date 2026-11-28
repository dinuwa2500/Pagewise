import 'package:flutter_test/flutter_test.dart';
import 'package:pagewise/core/utils/file_utils.dart';
import 'package:pagewise/features/library/data/models/book_model.dart';

void main() {
  group('BookModel Tests', () {
    test('Calculates reading progress correctly', () {
      final now = DateTime.now();
      final book = BookModel(
        id: '1',
        title: 'Moby Dick',
        filePath: '/path/moby.pdf',
        totalPages: 100,
        lastReadPage: 25,
        lastOpenedAt: now,
        createdAt: now,
      );

      expect(book.progress, 0.25);
      expect(book.progressPercentage, 25);
    });

    test('Clamps progress to 1.0 if lastReadPage exceeds totalPages', () {
      final now = DateTime.now();
      final book = BookModel(
        id: '2',
        title: 'War and Peace',
        filePath: '/path/war.pdf',
        totalPages: 50,
        lastReadPage: 60,
        lastOpenedAt: now,
        createdAt: now,
      );

      expect(book.progress, 1.0);
      expect(book.progressPercentage, 100);
    });

    test('Serialization toMap and fromMap works symmetrically', () {
      final now = DateTime.now();
      final book = BookModel(
        id: 'test-uuid-123',
        title: 'The Great Gatsby',
        filePath: '/books/gatsby.pdf',
        coverPath: '/covers/gatsby.png',
        totalPages: 180,
        lastReadPage: 45,
        lastOpenedAt: now,
        createdAt: now,
        fileSizeBytes: 2048576,
      );

      final map = book.toMap();
      final reconstructed = BookModel.fromMap(map);

      expect(reconstructed.id, book.id);
      expect(reconstructed.title, book.title);
      expect(reconstructed.filePath, book.filePath);
      expect(reconstructed.coverPath, book.coverPath);
      expect(reconstructed.totalPages, book.totalPages);
      expect(reconstructed.lastReadPage, book.lastReadPage);
      expect(reconstructed.fileSizeBytes, book.fileSizeBytes);
    });
  });

  group('FileUtils Tests', () {
    test('Extracts human-readable title correctly', () {
      expect(FileUtils.extractTitle('crime_and_punishment.pdf'), 'Crime And Punishment');
      expect(FileUtils.extractTitle('the-art-of-war.pdf'), 'The Art Of War');
      expect(FileUtils.extractTitle('Dune_Frank_Herbert.pdf'), 'Dune Frank Herbert');
    });

    test('Formats file sizes properly', () {
      expect(FileUtils.formatFileSize(1024), '1.0 KB');
      expect(FileUtils.formatFileSize(1048576 * 5), '5.0 MB');
    });
  });
}
