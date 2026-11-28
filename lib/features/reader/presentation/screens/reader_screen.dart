import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../core/theme/reader_theme.dart';
import '../../../library/data/models/book_model.dart';
import '../../../library/presentation/controllers/library_controller.dart';
import '../widgets/jump_to_page_dialog.dart';
import '../widgets/reader_app_bar.dart';
import '../widgets/reader_bottom_bar.dart';
import '../widgets/reader_theme_selector.dart';
import '../widgets/table_of_contents_sheet.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  final BookModel book;

  const ReaderScreen({super.key, required this.book});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final PdfViewerController _pdfController;
  late int _currentPage;
  late int _totalPages;
  bool _showBars = false; // By default shows nothing except the page
  List<PdfOutlineNode>? _outline;
  ReaderThemeMode _themeMode = ReaderThemeMode.paper;
  bool _isDocumentReady = false;

  @override
  void initState() {
    super.initState();
    _pdfController = PdfViewerController();
    _currentPage = widget.book.lastReadPage;
    _totalPages = widget.book.totalPages;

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
  }

  void _goToPreviousPage() {
    if (_currentPage > 1) {
      final target = _currentPage - 1;
      _pdfController.goToPage(pageNumber: target);
      _onPageChanged(target);
    }
  }

  void _goToNextPage() {
    if (_currentPage < _totalPages) {
      final target = _currentPage + 1;
      _pdfController.goToPage(pageNumber: target);
      _onPageChanged(target);
    }
  }

  void _goToPage(int page) {
    final clamped = page.clamp(1, _totalPages > 0 ? _totalPages : 1);
    _pdfController.goToPage(pageNumber: clamped);
    _onPageChanged(clamped);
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

  void _openTableOfContents() {
    final theme = ReaderThemeOption.getByMode(_themeMode);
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

  void _openThemeSelector() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ReaderThemeSelectorSheet(
        currentMode: _themeMode,
        onSelectMode: (mode) {
          setState(() {
            _themeMode = mode;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = ReaderThemeOption.getByMode(_themeMode);

    return Scaffold(
      backgroundColor: currentTheme.backgroundColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The PDF Viewer with horizontal page-by-page layout
          PdfViewer.file(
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
          ),

          // Tap gesture zones: left tap = prev page, right tap = next page, center tap = toggle bars
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;

                return GestureDetector(
                  behavior: HitTestBehavior.translucent,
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

          // Top App Bar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ReaderAppBar(
              title: widget.book.title,
              isVisible: _showBars,
              onBack: () => Navigator.of(context).pop(),
              onOpenToc: _openTableOfContents,
              onOpenJumpToPage: _openJumpToPage,
              onOpenThemeSelector: _openThemeSelector,
              themeOption: currentTheme,
            ),
          ),

          // Bottom Navigation Bar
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

          // Loading indicator while document initializes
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
