import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../settings/data/models/paper_feel_settings.dart';

class PageTurnFeedback {
  PageTurnFeedback._();

  static void play(bool enabled) {
    if (!enabled) return;
    try {
      SystemSound.play(SystemSoundType.click);
      HapticFeedback.selectionClick();
    } catch (_) {
      // Ignored if platform does not support
    }
  }
}

/// Renders a dynamic 60fps page-turn visual effect:
/// - Slide with paper drop shadow
/// - Soft page-curl with 3D perspective, specular highlight, and cast shadow
class PageTurnVisualEffect extends StatelessWidget {
  final Animation<double> animation;
  final bool isForward;
  final PageTurnAnimationType animationType;
  final bool isDark;

  const PageTurnVisualEffect({
    super.key,
    required this.animation,
    required this.isForward,
    required this.animationType,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final progress = animation.value;
        if (progress <= 0.0 || progress >= 1.0) return const SizedBox.shrink();

        if (animationType == PageTurnAnimationType.curl) {
          return _buildPageCurl(context, progress);
        } else {
          return _buildSlideShadow(context, progress);
        }
      },
    );
  }

  Widget _buildSlideShadow(BuildContext context, double progress) {
    // Dynamic lifting paper shadow moving across the edge
    final width = MediaQuery.of(context).size.width;
    final shadowX = isForward ? width * (1.0 - progress) : width * progress;
    final shadowOpacity = (math.sin(progress * math.pi) * 0.45).clamp(0.0, 1.0);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Moving edge drop shadow
          Positioned(
            left: isForward ? shadowX - 30 : shadowX - 10,
            top: 0,
            bottom: 0,
            width: 40,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: isForward ? Alignment.centerRight : Alignment.centerLeft,
                  end: isForward ? Alignment.centerLeft : Alignment.centerRight,
                  colors: [
                    Colors.black.withAlpha((shadowOpacity * (isDark ? 120 : 70)).round()),
                    Colors.black.withAlpha((shadowOpacity * (isDark ? 50 : 25)).round()),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageCurl(BuildContext context, double progress) {
    final width = MediaQuery.of(context).size.width;
    final curlWidth = width * 0.65 * (1.0 - (progress - 0.5).abs() * 2);
    final curlAngle = (isForward ? -1 : 1) * (0.08 * math.sin(progress * math.pi));
    final curlAlpha = (math.sin(progress * math.pi) * 255).round().clamp(0, 255);

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 3D Curled page edge highlight & cast shadow
          Positioned(
            right: isForward ? 0 : null,
            left: isForward ? null : 0,
            top: 0,
            bottom: 0,
            width: curlWidth.clamp(10.0, width * 0.5),
            child: Transform(
              alignment: isForward ? Alignment.centerRight : Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(curlAngle),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: isForward ? Alignment.centerRight : Alignment.centerLeft,
                    end: isForward ? Alignment.centerLeft : Alignment.centerRight,
                    colors: [
                      Colors.white.withAlpha((curlAlpha * 0.12).round()),
                      Colors.transparent,
                      Colors.black.withAlpha((curlAlpha * (isDark ? 0.35 : 0.18)).round()),
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
