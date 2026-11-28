import 'package:flutter/material.dart';
import '../../data/models/highlight_model.dart';

/// Paints saved highlights and note indicators directly on the current page.
class PageHighlightsLayer extends StatelessWidget {
  final List<HighlightModel> highlights;
  final ValueChanged<HighlightModel>? onHighlightTap;

  const PageHighlightsLayer({
    super.key,
    required this.highlights,
    this.onHighlightTap,
  });

  @override
  Widget build(BuildContext context) {
    if (highlights.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;

        return Stack(
          children: highlights.map((h) {
            final top = (h.normalizedY * height) - 18;

            return Positioned(
              left: 24,
              right: 24,
              top: top.clamp(10.0, height - 40),
              child: GestureDetector(
                onTap: () => onHighlightTap?.call(h),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: h.color.withAlpha(85),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: h.color.withAlpha(60),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          h.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'serif',
                            fontSize: 13,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (h.note != null && h.note!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(200),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.note_alt_rounded,
                            size: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
