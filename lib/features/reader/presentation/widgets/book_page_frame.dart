import 'package:flutter/material.dart';

/// Wraps the reading area with realistic physical book cues:
/// - Faint spine / gutter gradient shadow along the book binding crease
/// - Soft outer page edge drop shadows
/// - Thin multi-layered page-stack effect on the right/bottom edges
class BookPageFrame extends StatelessWidget {
  final Widget child;
  final bool enableSpineShadow;
  final bool enablePageStack;
  final bool isDark;

  const BookPageFrame({
    super.key,
    required this.child,
    this.enableSpineShadow = true,
    this.enablePageStack = true,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Main PDF Page Content
        child,

        // Spine / Gutter Gradient Shadow (Left binding edge)
        if (enableSpineShadow)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 26,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      (isDark ? Colors.black : const Color(0xFF1F140A)).withAlpha(isDark ? 85 : 38),
                      (isDark ? Colors.black : const Color(0xFF1F140A)).withAlpha(isDark ? 35 : 14),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
            ),
          ),

        // Page-Stack Effect on the Right Edge (stacked paper sheets block)
        if (enablePageStack)
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 8,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Layer 1 (innermost stack line)
                  Container(
                    width: 1,
                    color: (isDark ? const Color(0xFF33302C) : const Color(0xFFDFD5C5)).withAlpha(120),
                  ),
                  const SizedBox(width: 1),
                  // Layer 2 (middle stack line)
                  Container(
                    width: 1.5,
                    color: (isDark ? const Color(0xFF282522) : const Color(0xFFD4C9B7)).withAlpha(160),
                  ),
                  const SizedBox(width: 1),
                  // Layer 3 (outermost stack edge)
                  Container(
                    width: 2,
                    decoration: BoxDecoration(
                      color: (isDark ? const Color(0xFF1E1C1A) : const Color(0xFFC7BCAB)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDark ? 80 : 30),
                          blurRadius: 4,
                          offset: const Offset(1, 0),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Page-Stack Effect along the Bottom Edge
        if (enablePageStack)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 4,
            child: IgnorePointer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: 1,
                    color: (isDark ? const Color(0xFF33302C) : const Color(0xFFDFD5C5)).withAlpha(100),
                  ),
                  Container(
                    height: 1.5,
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF242220) : const Color(0xFFD0C5B3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(isDark ? 60 : 25),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
