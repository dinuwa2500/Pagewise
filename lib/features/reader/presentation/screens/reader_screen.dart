import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../core/theme/reader_theme.dart';
import '../../../library/data/models/book_model.dart';
import '../../../library/presentation/controllers/library_controller.dart';
import '../../../settings/presentation/controllers/paper_feel_controller.dart';
import '../controllers/bookmarks_controller.dart';
import '../widgets/book_page_frame.dart';
import '../widgets/bookmarks_and_highlights_sheet.dart';
import '../widgets/continue_reading_banner.dart';
import '../widgets/dimming_and_warmth_overlay.dart';
import '../widgets/highlight_creator_dialog.dart';
import '../widgets/jump_to_page_dialog.dart';
import '../widgets/page_highlights_layer.dart';
import '../widgets/page_turn_transition.dart';
import '../widgets/paper_feel_bottom_sheet.dart';
import '../widgets/paper_noise_overlay.dart';
import '../widgets/reader_app_bar.dart';
import '../widgets/reader_bottom_bar.dart';
import '../widgets/reading_ruler_overlay.dart';
import '../widgets/table_of_contents_sheet.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  final BookModel book;

  const ReaderScreen({super.key, required this.book});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> with SingleTickerProviderStateMixin {
  late final PdfViewerController _pdfController;
  late int _currentPage;
  late int _totalPages;
  bool _showBars = false; // By default shows nothing except the page
  List<PdfOutlineNode>? _outline;
  bool _isDocumentReady = false;

  // 60fps Page-turn animation controller
  late final AnimationController _turnAnimController;
  bool _isTurnForward = true;

  // Periodic position saver (every 3 seconds)
  Timer? _periodicSaveTimer;

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();
    _currentPage = widget.book.lastReadPage;
    _totalPages = widget.book.totalPages;

    _turnAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    // Start periodic reading position auto-save
    _periodicSaveTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _saveExactReadingPosition();
    });

    // Apply immersive mode by default
    _updateSystemUi();
  }

  void _updateSystemUi() {
    if (_showBars) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual,
        overlays: SystemUiOverlay.values,
      );
    } else {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
      );
    }
  }

  @override
  void dispose() {
    _periodicSaveTimer?.cancel();
    _turnAnimController.dispose();
    // Restore system UI when leaving reader
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _toggleBars() {
    setState(() {
      _showBars = !_showBars;
    });
    _updateSystemUi();
  }

  void _onPageChanged(int? pageNumber) {
    if (pageNumber == null || pageNumber == _currentPage) return;
    setState(() {
      _currentPage = pageNumber;
    });

    // Save reading progress to Hive
    ref.read(libraryControllerProvider.notifier).updateProgress(
          widget.book.id,
          pageNumber,
        );
    _saveExactReadingPosition();
  }

  Future<void> _saveExactReadingPosition() async {
    if (!_isDocumentReady || !mounted) return;
    try {
      String? paragraph;
      if (_currentPage <= _totalPages) {
        final text = await _pdfController.document.pages[_currentPage - 1].loadText();
        if (text != null && text.fullText.trim().isNotEmpty) {
          final clean = text.fullText.replaceAll('\r\n', '\n');
          final paragraphs = clean
              .split(RegExp(r'\n\s*\n'))
              .map((p) => p.trim())
              .where((p) => p.length > 20)
              .toList();

          paragraph = paragraphs.isNotEmpty ? paragraphs.first : clean.trim();
          if (paragraph.length > 180) {
            paragraph = '${paragraph.substring(0, 177)}...';
          }
        }
      }

      final matrix = _pdfController.value;
      final scrollX = matrix.storage[12];
      final scrollY = matrix.storage[13];

      await ref.read(bookmarksControllerProvider(widget.book.id).notifier).savePeriodicPosition(
            pageNumber: _currentPage,
            scrollX: scrollX,
            scrollY: scrollY,
            lastParagraph: paragraph,
          );
    } catch (_) {
      // Ignored
    }
  }

  void _triggerTurnAnimation({required bool isForward}) {
    final paperFeel = ref.read(paperFeelControllerProvider);
    _isTurnForward = isForward;
    PageTurnFeedback.play(paperFeel.enablePageTurnSound);
    _turnAnimController.forward(from: 0.0);
  }

  void _goToPreviousPage() {
    if (_currentPage > 1) {
      _triggerTurnAnimation(isForward: false);
      final target = _currentPage - 1;
      _pdfController.goToPage(pageNumber: target);
      _onPageChanged(target);
    }
  }

  void _goToNextPage() {
    if (_currentPage < _totalPages) {
      _triggerTurnAnimation(isForward: true);
      final target = _currentPage + 1;
      _pdfController.goToPage(pageNumber: target);
      _onPageChanged(target);
    }
  }

  void _goToPage(int page) {
    final clamped = page.clamp(1, _totalPages > 0 ? _totalPages : 1);
    if (clamped != _currentPage) {
      _triggerTurnAnimation(isForward: clamped > _currentPage);
      _pdfController.goToPage(pageNumber: clamped);
      _onPageChanged(clamped);
    }
  }

  Future<void> _loadOutline() async {
    try {
      if (_pdfController.isReady) {
        final outline = await _pdfController.document.loadOutline();
        if (mounted) {
          setState(() {
            _outline = outline;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _outline = const [];
        });
      }
    }
  }

  Future<String> _extractPageSnippet(int page) async {
    try {
      if (_pdfController.isReady && page <= _totalPages) {
        final raw = await _pdfController.document.pages[page - 1].loadText();
        if (raw != null && raw.fullText.trim().isNotEmpty) {
          final words = raw.fullText.trim().replaceAll(RegExp(r'\s+'), ' ');
          return words.length > 100 ? '${words.substring(0, 97)}...' : words;
        }
      }
    } catch (_) {}
    return 'Page $page';
  }

  void _toggleBookmark() async {
    final snippet = await _extractPageSnippet(_currentPage);
    await ref.read(bookmarksControllerProvider(widget.book.id).notifier).toggleBookmark(_currentPage, snippet);

    final isNowBookmarked = ref.read(bookmarksControllerProvider(widget.book.id)).isBookmarked(_currentPage);
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isNowBookmarked ? 'Page $_currentPage bookmarked' : 'Bookmark removed'),
          duration: const Duration(milliseconds: 1500),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openBookmarksAndHighlights(ReaderThemeOption theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookmarksAndHighlightsSheet(
        bookId: widget.book.id,
        onJumpToPage: _goToPage,
        themeOption: theme,
      ),
    );
  }

  void _handlePageLongPress(Offset localPosition, Size pageSize) async {
    final normalizedY = (localPosition.dy / pageSize.height).clamp(0.05, 0.95);
    String extractedText = '';

    try {
      if (_pdfController.isReady && _currentPage <= _totalPages) {
        final raw = await _pdfController.document.pages[_currentPage - 1].loadText();
        if (raw != null && raw.fullText.trim().isNotEmpty) {
          final lines = raw.fullText.split('\n').where((l) => l.trim().isNotEmpty).toList();
          if (lines.isNotEmpty) {
            final targetIdx = (normalizedY * lines.length).floor().clamp(0, lines.length - 1);
            extractedText = lines[targetIdx].trim();
          }
        }
      }
    } catch (_) {}

    if (extractedText.isEmpty) {
      extractedText = 'Passage on page $_currentPage';
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => HighlightCreatorDialog(
        pageNumber: _currentPage,
        initialText: extractedText,
        onSave: (result) {
          ref.read(bookmarksControllerProvider(widget.book.id).notifier).addHighlight(
                pageNumber: _currentPage,
                text: result.text,
                colorIndex: result.colorIndex,
                note: result.note,
                normalizedY: normalizedY,
              );
        },
      ),
    );
  }

  void _openTableOfContents(ReaderThemeOption theme) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TableOfContentsSheet(
        outline: _outline,
        themeOption: theme,
        onSelectNode: (node) {
          if (node.dest != null) {
            _pdfController.goToDest(node.dest!);
            _onPageChanged(node.dest!.pageNumber);
          }
        },
      ),
    );
  }

  void _openJumpToPage() {
    showDialog(
      context: context,
      builder: (_) => JumpToPageDialog(
        currentPage: _currentPage,
        totalPages: _totalPages,
        onPageSelected: (page) => _goToPage(page),
      ),
    );
  }

  void _openPaperFeelSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const PaperFeelBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paperFeel = ref.watch(paperFeelControllerProvider);
    final bookmarksState = ref.watch(bookmarksControllerProvider(widget.book.id));
    final bookmarksController = ref.read(bookmarksControllerProvider(widget.book.id).notifier);

    final currentTheme = ReaderThemeOption.getByMode(paperFeel.themeMode);
    final isDark = currentTheme.brightness == Brightness.dark;
    final isCurrentBookmarked = bookmarksState.isBookmarked(_currentPage);

    // Build the core PDF viewer widget
    final pdfWidget = PdfViewer.file(
      widget.book.filePath,
      controller: _pdfController,
      initialPageNumber: widget.book.lastReadPage,
      params: PdfViewerParams(
        margin: 0.0,
        backgroundColor: currentTheme.backgroundColor,
        pageAnchor: PdfPageAnchor.center,
        panAxis: PanAxis.horizontal,
        // Horizontal page-by-page layout
        layoutPages: (pages, params) {
          final height = pages.fold(0.0, (prev, page) => math.max(prev, page.height));
          final pageLayouts = <Rect>[];
          double x = 0;
          for (final page in pages) {
            pageLayouts.add(
              Rect.fromLTWH(
                x,
                (height - page.height) / 2,
                page.width,
                page.height,
              ),
            );
            x += page.width;
          }
          return PdfPageLayout(
            pageLayouts: pageLayouts,
            documentSize: Size(x, height),
          );
        },
        onViewerReady: (document, controller) {
          setState(() {
            _totalPages = document.pages.length;
            _isDocumentReady = true;
          });
          _loadOutline();
        },
        onPageChanged: _onPageChanged,
      ),
    );

    // Apply ColorFilter matrix (Sepia, Paper tint, or Night mode inversion)
    final filteredViewer = currentTheme.colorFilter != null
        ? ColorFiltered(
            colorFilter: currentTheme.colorFilter!,
            child: pdfWidget,
          )
        : pdfWidget;

    return Scaffold(
      backgroundColor: currentTheme.backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Physical Book Page Frame (Spine Gutter Shadow + Layered Page Stack Effect)
          BookPageFrame(
            enableSpineShadow: paperFeel.enableBookSpineShadow,
            enablePageStack: paperFeel.enablePageStackEffect,
            isDark: isDark,
            child: filteredViewer,
          ),

          // 2. Saved Highlights Layer on Current Page
          PageHighlightsLayer(
            highlights: bookmarksState.getHighlightsForPage(_currentPage),
            onHighlightTap: (h) {
              if (h.note != null && h.note!.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Note: ${h.note!}'),
                    duration: const Duration(seconds: 3),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),

          // 3. Subtle Paper-Grain Noise Texture Overlay (4% opacity)
          if (paperFeel.enablePaperTexture)
            PaperNoiseOverlay(
              opacity: paperFeel.paperTextureOpacity,
              isDark: isDark,
            ),

          // 4. Line Marker / Reading Ruler (Drag vertically, saved per page)
          if (bookmarksState.isRulerEnabled)
            ReadingRulerOverlay(
              normalizedY: bookmarksState.getRulerY(_currentPage),
              onPositionChanged: (y) {
                bookmarksController.updateRulerPosition(_currentPage, y);
              },
              isDark: isDark,
            ),

          // 5. Smooth 60fps Page-Turn Animation (Curl / Slide with shadow)
          PageTurnVisualEffect(
            animation: _turnAnimController,
            isForward: _isTurnForward,
            animationType: paperFeel.pageTurnAnimation,
            isDark: isDark,
          ),

          // 6. In-Reader Brightness Dimming (below hardware min) + Auto Warm Light (circadian)
          DimmingAndWarmthOverlay(
            brightness: paperFeel.readerBrightness,
            autoWarmLight: paperFeel.autoWarmLight,
            warmthIntensity: paperFeel.warmLightIntensity,
            currentWarmthFactor: paperFeel.getCurrentWarmthFactor(),
          ),

          // 7. Tap and Long-press gesture zones
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onLongPressStart: (details) {
                    _handlePageLongPress(details.localPosition, Size(width, height));
                  },
                  onTapUp: (details) {
                    final dx = details.localPosition.dx;
                    final dy = details.localPosition.dy;

                    // If bars are currently showing and user taps near top or bottom bars, let bars handle it
                    if (_showBars) {
                      if (dy < kToolbarHeight + 50 || dy > height - 120) {
                        return;
                      }
                      _toggleBars();
                      return;
                    }

                    // Tapping center 60% of screen toggles top and bottom bars
                    if (dx > width * 0.20 && dx < width * 0.80) {
                      _toggleBars();
                    } else if (dx <= width * 0.20) {
                      // Tap left side: previous page
                      _goToPreviousPage();
                    } else {
                      // Tap right side: next page
                      _goToNextPage();
                    }
                  },
                );
              },
            ),
          ),

          // 8. Reopen "Continue from page X" Banner with last paragraph
          if (bookmarksState.showContinueBanner && bookmarksState.lastSavedPosition != null)
            Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: ContinueReadingBanner(
                pageNumber: (bookmarksState.lastSavedPosition!['pageNumber'] as num?)?.toInt() ?? 1,
                lastParagraph: (bookmarksState.lastSavedPosition!['lastParagraph'] as String?) ?? 'Your previous reading session',
                backgroundColor: currentTheme.backgroundColor,
                textColor: currentTheme.textColor,
                onResume: () {
                  final target = (bookmarksState.lastSavedPosition!['pageNumber'] as num?)?.toInt() ?? 1;
                  _goToPage(target);
                },
                onDismiss: () => bookmarksController.dismissContinueBanner(),
              ),
            ),

          // 9. Top App Bar (Slides in when center is tapped)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ReaderAppBar(
              title: widget.book.title,
              isVisible: _showBars,
              onBack: () => Navigator.of(context).pop(),
              onOpenToc: () => _openTableOfContents(currentTheme),
              onOpenJumpToPage: _openJumpToPage,
              onOpenThemeSelector: _openPaperFeelSettings,
              isCurrentPageBookmarked: isCurrentBookmarked,
              onToggleBookmark: _toggleBookmark,
              onOpenBookmarksAndHighlights: () => _openBookmarksAndHighlights(currentTheme),
              isRulerEnabled: bookmarksState.isRulerEnabled,
              onToggleRuler: () => bookmarksController.toggleRuler(),
              themeOption: currentTheme,
            ),
          ),

          // 10. Bottom Navigation Bar (Slides in when center is tapped)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ReaderBottomBar(
              currentPage: _currentPage,
              totalPages: _totalPages,
              isVisible: _showBars,
              onPageChanged: _goToPage,
              onPreviousPage: _goToPreviousPage,
              onNextPage: _goToNextPage,
              onOpenJumpToPage: _openJumpToPage,
              themeOption: currentTheme,
            ),
          ),

          // 11. Loading indicator while document initializes
          if (!_isDocumentReady)
            Container(
              color: currentTheme.backgroundColor,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: currentTheme.textColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Opening book...',
                      style: TextStyle(
                        color: currentTheme.textColor,
                        fontFamily: 'serif',
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
