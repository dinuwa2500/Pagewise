import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pagewise/core/theme/reader_theme.dart';
import 'package:pagewise/core/utils/file_utils.dart';
import 'package:pagewise/features/library/data/models/book_model.dart';
import 'package:pagewise/features/reader/data/models/bookmark_model.dart';
import 'package:pagewise/features/reader/data/models/highlight_model.dart';
import 'package:pagewise/features/settings/data/models/paper_feel_settings.dart';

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

  group('Bookmark & Highlight Tests', () {
    test('BookmarkModel serialization toMap and fromMap', () {
      final now = DateTime.now();
      final bookmark = BookmarkModel(
        id: 'bm-1',
        bookId: 'book-100',
        pageNumber: 42,
        snippet: 'It was the best of times, it was the worst of times...',
        createdAt: now,
      );

      final map = bookmark.toMap();
      final restored = BookmarkModel.fromMap(map);

      expect(restored.id, 'bm-1');
      expect(restored.bookId, 'book-100');
      expect(restored.pageNumber, 42);
      expect(restored.snippet, bookmark.snippet);
      expect(restored.createdAt.millisecondsSinceEpoch, now.millisecondsSinceEpoch);
    });

    test('HighlightModel serialization and 4-color palette', () {
      expect(HighlightColors.palette.length, 4);

      final now = DateTime.now();
      final highlight = HighlightModel(
        id: 'hl-1',
        bookId: 'book-100',
        pageNumber: 15,
        text: 'All happy families are alike; each unhappy family is unhappy in its own way.',
        colorIndex: 2, // Sky blue
        note: 'Memorable opening line',
        normalizedY: 0.28,
        createdAt: now,
      );

      expect(highlight.color, HighlightColors.palette[2]);

      final map = highlight.toMap();
      final restored = HighlightModel.fromMap(map);

      expect(restored.id, highlight.id);
      expect(restored.text, highlight.text);
      expect(restored.colorIndex, 2);
      expect(restored.note, 'Memorable opening line');
      expect(restored.normalizedY, 0.28);
    });
  });

  group('PaperFeelSettings Tests', () {
    test('PaperFeelSettings serialization toMap/fromMap', () {
      const settings = PaperFeelSettings(
        themeMode: ReaderThemeMode.sepia,
        enablePaperTexture: true,
        paperTextureOpacity: 0.04,
        enableBookSpineShadow: true,
        enablePageStackEffect: true,
        pageTurnAnimation: PageTurnAnimationType.curl,
        enablePageTurnSound: true,
        readerBrightness: 0.75,
        autoWarmLight: true,
        warmLightIntensity: 0.8,
      );

      final map = settings.toMap();
      final restored = PaperFeelSettings.fromMap(map);

      expect(restored.themeMode, ReaderThemeMode.sepia);
      expect(restored.enablePaperTexture, true);
      expect(restored.paperTextureOpacity, 0.04);
      expect(restored.pageTurnAnimation, PageTurnAnimationType.curl);
      expect(restored.readerBrightness, 0.75);
      expect(restored.warmLightIntensity, 0.8);
    });

    test('ReaderThemeOption presets have expected theme modes and matrices', () {
      expect(ReaderThemeOption.presets.length, 4);

      final paper = ReaderThemeOption.getByMode(ReaderThemeMode.paper);
      expect(paper.backgroundColor.toARGB32(), 0xFFFBF7EE);
      expect(paper.colorFilter, isNotNull);

      final sepia = ReaderThemeOption.getByMode(ReaderThemeMode.sepia);
      expect(sepia.backgroundColor.toARGB32(), 0xFFF4ECD8);
      expect(sepia.colorFilter, isNotNull);

      final night = ReaderThemeOption.getByMode(ReaderThemeMode.night);
      expect(night.brightness, Brightness.dark);
      expect(night.colorFilter, isNotNull);

      final white = ReaderThemeOption.getByMode(ReaderThemeMode.classicWhite);
      expect(white.colorFilter, isNull);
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
