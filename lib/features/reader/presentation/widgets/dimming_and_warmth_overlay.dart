import 'package:flutter/material.dart';

/// Overlays software brightness dimming (which can go below hardware minimums)
/// and an auto-warm candlelight filter (which reduces blue light after sunset).
class DimmingAndWarmthOverlay extends StatelessWidget {
  final double brightness; // 0.1 to 1.0
  final bool autoWarmLight;
  final double warmthIntensity; // 0.0 to 1.0
  final double currentWarmthFactor; // 0.0 to 1.0 based on device time

  const DimmingAndWarmthOverlay({
    super.key,
    required this.brightness,
    required this.autoWarmLight,
    required this.warmthIntensity,
    required this.currentWarmthFactor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBrightness = brightness.clamp(0.05, 1.0);
    final dimOpacity = (1.0 - effectiveBrightness) * 0.75;

    final effectiveWarmth = autoWarmLight ? (currentWarmthFactor * warmthIntensity).clamp(0.0, 1.0) : 0.0;
    final warmthAlpha = (effectiveWarmth * 0.22 * 255).round().clamp(0, 255);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Auto Warm Light (Candlelight Amber tint for blue light reduction)
          if (warmthAlpha > 0)
            Container(
              color: const Color(0xFFFF9E43).withAlpha(warmthAlpha),
            ),

          // Deep Software Dimming (allows dimming well below hardware minimums)
          if (dimOpacity > 0.01)
            Container(
              color: Colors.black.withAlpha((dimOpacity * 255).round()),
            ),
        ],
      ),
    );
  }
}
