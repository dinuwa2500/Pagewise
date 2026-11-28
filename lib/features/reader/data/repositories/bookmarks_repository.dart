import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/bookmark_model.dart';
import '../models/highlight_model.dart';

final bookmarksRepositoryProvider = Provider<BookmarksRepository>((ref) {
  return BookmarksRepository();
});

class BookmarksRepository {
  // --- BOOKMARKS ---

  List<BookmarkModel> getBookmarksForBook(String bookId) {
    final box = HiveService.bookmarksBox;
    final list = <BookmarkModel>[];
    for (final key in box.keys) {
      if (key.toString().startsWith('${bookId}_')) {
        final val = box.get(key);
        if (val is Map) {
          list.add(BookmarkModel.fromMap(val));
        }
      }
    }
    // Sort by page number, then by creation date
    list.sort((a, b) {
      final pageComp = a.pageNumber.compareTo(b.pageNumber);
      if (pageComp != 0) return pageComp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<void> saveBookmark(BookmarkModel bookmark) async {
    final box = HiveService.bookmarksBox;
    final key = '${bookmark.bookId}_${bookmark.id}';
    await box.put(key, bookmark.toMap());
  }

  Future<void> deleteBookmark(String bookId, String bookmarkId) async {
    final box = HiveService.bookmarksBox;
    final key = '${bookId}_$bookmarkId';
    await box.delete(key);
  }

  bool isPageBookmarked(String bookId, int pageNumber) {
    final box = HiveService.bookmarksBox;
    for (final key in box.keys) {
      if (key.toString().startsWith('${bookId}_')) {
        final val = box.get(key);
        if (val is Map && (val['pageNumber'] as num?)?.toInt() == pageNumber) {
          return true;
        }
      }
    }
    return false;
  }

  // --- HIGHLIGHTS & NOTES ---

  List<HighlightModel> getHighlightsForBook(String bookId) {
    final box = HiveService.highlightsBox;
    final list = <HighlightModel>[];
    for (final key in box.keys) {
      if (key.toString().startsWith('${bookId}_')) {
        final val = box.get(key);
        if (val is Map) {
          list.add(HighlightModel.fromMap(val));
        }
      }
    }
    list.sort((a, b) {
      final pageComp = a.pageNumber.compareTo(b.pageNumber);
      if (pageComp != 0) return pageComp;
      return a.normalizedY.compareTo(b.normalizedY);
    });
    return list;
  }

  Future<void> saveHighlight(HighlightModel highlight) async {
    final box = HiveService.highlightsBox;
    final key = '${highlight.bookId}_${highlight.id}';
    await box.put(key, highlight.toMap());
  }

  Future<void> deleteHighlight(String bookId, String highlightId) async {
    final box = HiveService.highlightsBox;
    final key = '${bookId}_$highlightId';
    await box.delete(key);
  }

  // --- LINE MARKER (READING RULER) PER PAGE ---

  Map<int, double> getRulerPositions(String bookId) {
    final box = HiveService.rulersBox;
    final data = box.get(bookId);
    final map = <int, double>{};
    if (data is Map) {
      data.forEach((k, v) {
        final page = int.tryParse(k.toString());
        final y = (v as num?)?.toDouble();
        if (page != null && y != null) {
          map[page] = y;
        }
      });
    }
    return map;
  }

  Future<void> saveRulerPosition(String bookId, int pageNumber, double normalizedY) async {
    final box = HiveService.rulersBox;
    final existing = getRulerPositions(bookId);
    existing[pageNumber] = normalizedY;
    final data = existing.map((k, v) => MapEntry(k.toString(), v));
    await box.put(bookId, data);
  }

  // --- POSITION & CONTINUATION BANNER ---

  Future<void> saveReadingPosition({
    required String bookId,
    required int pageNumber,
    required double scrollX,
    required double scrollY,
    required String? lastParagraph,
  }) async {
    final box = HiveService.settingsBox;
    await box.put('position_$bookId', {
      'pageNumber': pageNumber,
      'scrollX': scrollX,
      'scrollY': scrollY,
      'lastParagraph': lastParagraph,
      'savedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Map<String, dynamic>? getReadingPosition(String bookId) {
    final box = HiveService.settingsBox;
    final data = box.get('position_$bookId');
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }
}
