import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class EmptyLibraryView extends StatelessWidget {
  final VoidCallback onImport;

  const EmptyLibraryView({super.key, required this.onImport});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Decorative Bookstack Illustration
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark
                    ? AppColors.darkCardBorder.withAlpha(120)
                    : AppColors.paperSepia.withAlpha(200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(isDark ? 50 : 20),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.auto_stories_rounded,
                size: 58,
                color: isDark ? AppColors.deepAmber : AppColors.leatherBrown,
              ),
            ),

            const SizedBox(height: 28),

            Text(
              'Your Bookshelf is Waiting',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: isDark ? AppColors.textLight : AppColors.textDark,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'Import your favorite PDF documents and ebooks to experience pure, physical-feel book reading.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.textLightMuted : AppColors.textMuted,
                height: 1.45,
              ),
            ),

            const SizedBox(height: 32),

            ElevatedButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Import Your First PDF',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
