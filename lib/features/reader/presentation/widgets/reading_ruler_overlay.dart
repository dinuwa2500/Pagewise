import 'package:flutter/material.dart';

/// Translucent reading ruler (line marker) that the user can drag vertically
/// across the page to focus on individual lines of text.
class ReadingRulerOverlay extends StatelessWidget {
  final double normalizedY; // 0.0 to 1.0 relative screen height
  final ValueChanged<double> onPositionChanged;
  final bool isDark;

  const ReadingRulerOverlay({
    super.key,
    required this.normalizedY,
    required this.onPositionChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenHeight = constraints.maxHeight;
        const rulerHeight = 44.0;
        final topPosition = (normalizedY * screenHeight) - (rulerHeight / 2);

        return Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: topPosition.clamp(0.0, screenHeight - rulerHeight),
              height: rulerHeight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: (details) {
                  final newNormalizedY = (details.globalPosition.dy / screenHeight).clamp(0.05, 0.95);
                  onPositionChanged(newNormalizedY);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFFFFD54F).withAlpha(45)
                        : const Color(0xFFFFF176).withAlpha(70),
                    border: Border(
                      top: BorderSide(
                        color: isDark ? const Color(0xFFFFD54F).withAlpha(140) : const Color(0xFFFBC02D).withAlpha(160),
                        width: 1.5,
                      ),
                      bottom: BorderSide(
                        color: isDark ? const Color(0xFFFFD54F).withAlpha(140) : const Color(0xFFFBC02D).withAlpha(160),
                        width: 1.5,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(isDark ? 50 : 25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Drag grip handles on both edges
                      Positioned(
                        right: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black54 : Colors.white70,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              Icons.drag_handle_rounded,
                              size: 16,
                              color: isDark ? Colors.amber : const Color(0xFFB78103),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 8,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.black54 : Colors.white70,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Icon(
                              Icons.drag_handle_rounded,
                              size: 16,
                              color: isDark ? Colors.amber : const Color(0xFFB78103),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
