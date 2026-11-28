import 'package:flutter/material.dart';
import '../../../../core/theme/reader_theme.dart';

class ReaderBottomBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isVisible;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final VoidCallback onOpenJumpToPage;
  final ReaderThemeOption themeOption;

  const ReaderBottomBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.isVisible,
    required this.onPageChanged,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onOpenJumpToPage,
    required this.themeOption,
  });

  @override
  Widget build(BuildContext context) {
    final validTotal = totalPages > 0 ? totalPages : 1;
    final validCurrent = currentPage.clamp(1, validTotal);
    final percentage = ((validCurrent / validTotal) * 100).round();

    return AnimatedSlide(
      offset: isVisible ? Offset.zero : const Offset(0, 1),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            color: themeOption.toolbarColor.withAlpha(240),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(30),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Page number pill (clickable)
                  GestureDetector(
                    onTap: onOpenJumpToPage,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      decoration: BoxDecoration(
                        color: themeOption.textColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Page $validCurrent of $validTotal',
                            style: TextStyle(
                              color: themeOption.toolbarTextColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '•  $percentage%',
                            style: TextStyle(
                              color: themeOption.toolbarTextColor.withAlpha(180),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.unfold_more_rounded,
                            size: 14,
                            color: themeOption.toolbarTextColor.withAlpha(160),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Slider controls
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.chevron_left_rounded, color: themeOption.toolbarTextColor),
                        tooltip: 'Previous Page',
                        onPressed: validCurrent > 1 ? onPreviousPage : null,
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: themeOption.toolbarTextColor,
                            inactiveTrackColor: themeOption.textColor.withAlpha(40),
                            thumbColor: themeOption.toolbarTextColor,
                            overlayColor: themeOption.toolbarTextColor.withAlpha(30),
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          ),
                          child: Slider(
                            value: validCurrent.toDouble(),
                            min: 1.0,
                            max: validTotal.toDouble(),
                            divisions: validTotal > 1 ? validTotal - 1 : 1,
                            onChanged: (val) {
                              onPageChanged(val.round());
                            },
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.chevron_right_rounded, color: themeOption.toolbarTextColor),
                        tooltip: 'Next Page',
                        onPressed: validCurrent < validTotal ? onNextPage : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
