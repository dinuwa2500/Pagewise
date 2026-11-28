import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/reader_theme.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // Section: Reader Experience
          _buildSectionHeader('Reading Aesthetic', theme),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Default Reading Theme',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose the paper tone that feels most natural to your eyes.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.textLightMuted : AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: ReaderThemeOption.presets.map((preset) {
                          final isSelected = preset.mode == settings.defaultThemeMode;
                          return ChoiceChip(
                            label: Text(preset.label),
                            selected: isSelected,
                            selectedColor: isDark ? AppColors.deepAmber : AppColors.leatherBrown,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) => controller.setDefaultTheme(preset.mode),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Side Tap Zones for Page Turning'),
                  subtitle: const Text('Tap left 20% to turn back, right 20% to turn forward.'),
                  value: settings.enablePagingTapZones,
                  onChanged: (val) => controller.togglePagingTapZones(val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Keep Screen Awake'),
                  subtitle: const Text('Prevent display from sleeping while reading.'),
                  value: settings.keepScreenAwake,
                  onChanged: (val) => controller.toggleKeepScreenAwake(val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section: How to Read in Pagewise
          _buildSectionHeader('Book Reading Gestures', theme),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildGestureRow(
                    icon: Icons.touch_app_outlined,
                    title: 'Center Screen Tap',
                    description: 'Show or hide the top and bottom navigation bars. Hidden by default for full immersion.',
                    theme: theme,
                  ),
                  const SizedBox(height: 12),
                  _buildGestureRow(
                    icon: Icons.swipe_rounded,
                    title: 'Horizontal Page Turn',
                    description: 'Swipe horizontally or tap the left/right screen edges to flip pages one-by-one.',
                    theme: theme,
                  ),
                  const SizedBox(height: 12),
                  _buildGestureRow(
                    icon: Icons.pinch_outlined,
                    title: 'Pinch to Zoom',
                    description: 'Freely pinch and zoom in on small diagrams, footnotes, or fine print.',
                    theme: theme,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Section: About Pagewise
          _buildSectionHeader('About Pagewise', theme),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.deepAmber : AppColors.leatherBrown,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pagewise',
                            style: TextStyle(
                              fontFamily: 'serif',
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Stage 1 • Physical Book Reading Experience',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? AppColors.textLightMuted : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Pagewise is handcrafted to recreate the intimacy, stillness, and tactile pleasure of reading a printed physical book on modern Android phones.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.45,
                      color: isDark ? AppColors.textLight : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: AppColors.deepAmber,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildGestureRow({
    required IconData icon,
    required String title,
    required String description,
    required ThemeData theme,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppColors.deepAmber),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
