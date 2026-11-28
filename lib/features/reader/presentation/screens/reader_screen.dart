import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../../core/theme/reader_theme.dart';
import '../../../library/data/models/book_model.dart';
import '../../../library/presentation/controllers/library_controller.dart';
import '../../../settings/presentation/controllers/paper_feel_controller.dart';
import '../widgets/book_page_frame.dart';
import '../widgets/dimming_and_warmth_overlay.dart';
import '../widgets/jump_to_page_dialog.dart';
import '../widgets/page_turn_transition.dart';
import '../widgets/paper_feel_bottom_sheet.dart';
import '../widgets/paper_noise_overlay.dart';
import '../widgets/reader_app_bar.dart';
import '../widgets/reader_bottom_bar.dart';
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
    final currentTheme = ReaderThemeOption.getByMode(paperFeel.themeMode);
    final isDark = currentTheme.brightness == Brightness.dark;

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

          // 2. Subtle Paper-Grain Noise Texture Overlay (4% opacity)
          if (paperFeel.enablePaperTexture)
            PaperNoiseOverlay(
              opacity: paperFeel.paperTextureOpacity,
              isDark: isDark,
            ),

          // 3. Smooth 60fps Page-Turn Animation (Curl / Slide with shadow)
          PageTurnVisualEffect(
            animation: _turnAnimController,
            isForward: _isTurnForward,
            animationType: paperFeel.pageTurnAnimation,
            isDark: isDark,
          ),

          // 4. In-Reader Brightness Dimming (below hardware min) + Auto Warm Light (circadian)
          DimmingAndWarmthOverlay(
            brightness: paperFeel.readerBrightness,
            autoWarmLight: paperFeel.autoWarmLight,
            warmthIntensity: paperFeel.warmLightIntensity,
            currentWarmthFactor: paperFeel.getCurrentWarmthFactor(),
          ),

          // 5. Tap gesture zones: left tap = prev page, right tap = next page, center tap = toggle bars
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

          // 6. Top App Bar (Slides in when center is tapped)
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
              themeOption: currentTheme,
            ),
          ),

          // 7. Bottom Navigation Bar (Slides in when center is tapped)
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

          // 8. Loading indicator while document initializes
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
