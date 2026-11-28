import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/bookmark_model.dart';
import '../../data/models/highlight_model.dart';
import '../../data/repositories/bookmarks_repository.dart';

class BookmarksState {
  final List<BookmarkModel> bookmarks;
  final List<HighlightModel> highlights;
  final Map<int, double> rulerPositions;
  final bool isRulerEnabled;
  final Map<String, dynamic>? lastSavedPosition;
  final bool showContinueBanner;

  const BookmarksState({
    this.bookmarks = const [],
    this.highlights = const [],
    this.rulerPositions = const {},
    this.isRulerEnabled = false,
    this.lastSavedPosition,
    this.showContinueBanner = false,
  });

  bool isBookmarked(int pageNumber) {
    return bookmarks.any((b) => b.pageNumber == pageNumber);
  }

  double getRulerY(int pageNumber, {double defaultY = 0.35}) {
    return rulerPositions[pageNumber] ?? defaultY;
  }

  List<HighlightModel> getHighlightsForPage(int pageNumber) {
    return highlights.where((h) => h.pageNumber == pageNumber).toList();
  }

  BookmarksState copyWith({
    List<BookmarkModel>? bookmarks,
    List<HighlightModel>? highlights,
    Map<int, double>? rulerPositions,
    bool? isRulerEnabled,
    Map<String, dynamic>? lastSavedPosition,
    bool? showContinueBanner,
  }) {
    return BookmarksState(
      bookmarks: bookmarks ?? this.bookmarks,
      highlights: highlights ?? this.highlights,
      rulerPositions: rulerPositions ?? this.rulerPositions,
      isRulerEnabled: isRulerEnabled ?? this.isRulerEnabled,
      lastSavedPosition: lastSavedPosition ?? this.lastSavedPosition,
      showContinueBanner: showContinueBanner ?? this.showContinueBanner,
    );
  }
}

final bookmarksControllerProvider = NotifierProvider.family<BookmarksController, BookmarksState, String>((bookId) {
  return BookmarksController(bookId);
});

class BookmarksController extends Notifier<BookmarksState> {
  final String bookId;
  late final BookmarksRepository _repository;
  static const _uuid = Uuid();

  BookmarksController(this.bookId);

  @override
  BookmarksState build() {
    _repository = ref.read(bookmarksRepositoryProvider);

    final bookmarks = _repository.getBookmarksForBook(bookId);
    final highlights = _repository.getHighlightsForBook(bookId);
    final rulers = _repository.getRulerPositions(bookId);
    final lastPosition = _repository.getReadingPosition(bookId);

    // Show continue banner if book was previously opened and had a recorded position
    final shouldShowBanner = lastPosition != null &&
        ((lastPosition['pageNumber'] as num?)?.toInt() ?? 1) > 1 &&
        (lastPosition['lastParagraph'] as String?)?.isNotEmpty == true;

    return BookmarksState(
      bookmarks: bookmarks,
      highlights: highlights,
      rulerPositions: rulers,
      lastSavedPosition: lastPosition,
      showContinueBanner: shouldShowBanner,
    );
  }

  void dismissContinueBanner() {
    state = state.copyWith(showContinueBanner: false);
  }

  Future<void> toggleBookmark(int pageNumber, String snippet) async {
    final existing = state.bookmarks.where((b) => b.pageNumber == pageNumber).toList();
    if (existing.isNotEmpty) {
      // Remove
      for (final b in existing) {
        await _repository.deleteBookmark(bookId, b.id);
      }
    } else {
      // Add
      final newBookmark = BookmarkModel(
        id: _uuid.v4(),
        bookId: bookId,
        pageNumber: pageNumber,
        snippet: snippet.trim().isNotEmpty ? snippet.trim() : 'Page $pageNumber',
        createdAt: DateTime.now(),
      );
      await _repository.saveBookmark(newBookmark);
    }
    state = state.copyWith(bookmarks: _repository.getBookmarksForBook(bookId));
  }

  Future<void> deleteBookmark(String bookmarkId) async {
    await _repository.deleteBookmark(bookId, bookmarkId);
    state = state.copyWith(bookmarks: _repository.getBookmarksForBook(bookId));
  }

  Future<void> addHighlight({
    required int pageNumber,
    required String text,
    required int colorIndex,
    String? note,
    required double normalizedY,
  }) async {
    final highlight = HighlightModel(
      id: _uuid.v4(),
      bookId: bookId,
      pageNumber: pageNumber,
      text: text.trim().isNotEmpty ? text.trim() : 'Highlighted passage',
      colorIndex: colorIndex,
      note: note?.trim().isNotEmpty == true ? note!.trim() : null,
      normalizedY: normalizedY.clamp(0.05, 0.95),
      createdAt: DateTime.now(),
    );
    await _repository.saveHighlight(highlight);
    state = state.copyWith(highlights: _repository.getHighlightsForBook(bookId));
  }

  Future<void> deleteHighlight(String highlightId) async {
    await _repository.deleteHighlight(bookId, highlightId);
    state = state.copyWith(highlights: _repository.getHighlightsForBook(bookId));
  }

  void toggleRuler() {
    state = state.copyWith(isRulerEnabled: !state.isRulerEnabled);
  }

  Future<void> updateRulerPosition(int pageNumber, double normalizedY) async {
    final updated = Map<int, double>.from(state.rulerPositions);
    final clampedY = normalizedY.clamp(0.05, 0.95);
    updated[pageNumber] = clampedY;
    state = state.copyWith(rulerPositions: updated);
    await _repository.saveRulerPosition(bookId, pageNumber, clampedY);
  }

  Future<void> savePeriodicPosition({
    required int pageNumber,
    required double scrollX,
    required double scrollY,
    required String? lastParagraph,
  }) async {
    await _repository.saveReadingPosition(
      bookId: bookId,
      pageNumber: pageNumber,
      scrollX: scrollX,
      scrollY: scrollY,
      lastParagraph: lastParagraph,
    );
  }
}
