import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/reader_theme.dart';
import '../../../settings/data/models/paper_feel_settings.dart';
import '../../../settings/presentation/controllers/paper_feel_controller.dart';

class PaperFeelBottomSheet extends ConsumerWidget {
  const PaperFeelBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(paperFeelControllerProvider);
    final controller = ref.read(paperFeelControllerProvider.notifier);
    final currentTheme = ReaderThemeOption.getByMode(settings.themeMode);
    final isDark = currentTheme.brightness == Brightness.dark;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: currentTheme.backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 100 : 40),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: currentTheme.textColor.withAlpha(60),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: currentTheme.textColor),
                const SizedBox(width: 10),
                Text(
                  'Paper Feel & Aesthetics',
                  style: TextStyle(
                    color: currentTheme.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close, color: currentTheme.textColor),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          Divider(color: currentTheme.textColor.withAlpha(30), height: 1),

          // Scrollable Settings Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              children: [
                // 1. PAPER THEMES
                _buildSectionTitle('Paper & Tint Themes', currentTheme),
                const SizedBox(height: 10),
                Row(
                  children: ReaderThemeOption.presets.map((preset) {
                    final isSelected = preset.mode == settings.themeMode;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => controller.setThemeMode(preset.mode),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: preset.backgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? (preset.brightness == Brightness.light
                                      ? const Color(0xFF6B4226)
                                      : const Color(0xFFC67D26))
                                  : preset.textColor.withAlpha(40),
                              width: isSelected ? 2.5 : 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(20),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                                size: 18,
                                color: preset.textColor,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                preset.label,
                                style: TextStyle(
                                  color: preset.textColor,
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 22),

                // 2. IN-READER BRIGHTNESS (BELOW SYSTEM MINIMUM)
                _buildSectionTitle('In-Reader Brightness', currentTheme),
                const SizedBox(height: 4),
                Text(
                  'Software dimming allows reading in total darkness below the phone’s hardware minimum backlight.',
                  style: TextStyle(color: currentTheme.textColor.withAlpha(150), fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.brightness_2_outlined, size: 20, color: currentTheme.textColor),
                    Expanded(
                      child: Slider(
                        value: settings.readerBrightness,
                        min: 0.1,
                        max: 1.0,
                        divisions: 18,
                        label: '${(settings.readerBrightness * 100).round()}%',
                        activeColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                        inactiveColor: currentTheme.textColor.withAlpha(40),
                        onChanged: (val) => controller.setReaderBrightness(val),
                      ),
                    ),
                    Icon(Icons.brightness_7_rounded, size: 22, color: currentTheme.textColor),
                  ],
                ),

                const SizedBox(height: 16),

                // 3. AUTO WARM LIGHT (SUNSET-BASED BLUE LIGHT FILTER)
                _buildSectionTitle('Circadian Eye Comfort', currentTheme),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Auto Warm Light',
                    style: TextStyle(color: currentTheme.textColor, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Gradually reduces blue light after sunset with candlelight warmth based on local device time.',
                    style: TextStyle(color: currentTheme.textColor.withAlpha(150), fontSize: 12),
                  ),
                  value: settings.autoWarmLight,
                  activeTrackColor: const Color(0xFFE89A38),
                  onChanged: (val) => controller.toggleAutoWarmLight(val),
                ),
                if (settings.autoWarmLight) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Row(
                      children: [
                        Text('Warmth', style: TextStyle(color: currentTheme.textColor, fontSize: 12)),
                        Expanded(
                          child: Slider(
                            value: settings.warmLightIntensity,
                            min: 0.2,
                            max: 1.0,
                            divisions: 8,
                            activeColor: const Color(0xFFE89A38),
                            inactiveColor: currentTheme.textColor.withAlpha(40),
                            onChanged: (val) => controller.setWarmLightIntensity(val),
                          ),
                        ),
                        Text(
                          '${(settings.warmLightIntensity * 100).round()}%',
                          style: TextStyle(color: currentTheme.textColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // 4. PHYSICAL BOOK DEPTH CUES
                _buildSectionTitle('Physical Book Depth', currentTheme),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Paper-Grain Noise Texture (4%)',
                    style: TextStyle(color: currentTheme.textColor, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Adds organic micro-paper fibers across pages instead of sterile flat digital pixels.',
                    style: TextStyle(color: currentTheme.textColor.withAlpha(150), fontSize: 12),
                  ),
                  value: settings.enablePaperTexture,
                  activeTrackColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                  onChanged: (val) => controller.togglePaperTexture(val),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Spine & Gutter Gradient Shadow',
                    style: TextStyle(color: currentTheme.textColor, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Simulates the natural curved crease where pages meet the binding.',
                    style: TextStyle(color: currentTheme.textColor.withAlpha(150), fontSize: 12),
                  ),
                  value: settings.enableBookSpineShadow,
                  activeTrackColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                  onChanged: (val) => controller.toggleBookSpineShadow(val),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Layered Page-Stack Edge Effect',
                    style: TextStyle(color: currentTheme.textColor, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Displays subtle paper sheet layers on the outer margins.',
                    style: TextStyle(color: currentTheme.textColor.withAlpha(150), fontSize: 12),
                  ),
                  value: settings.enablePageStackEffect,
                  activeTrackColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                  onChanged: (val) => controller.togglePageStackEffect(val),
                ),

                const SizedBox(height: 16),

                // 5. PAGE-TURN ANIMATION & SOUND
                _buildSectionTitle('Page Turning & Tactile Feedback', currentTheme),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.flip_to_front_rounded, size: 16),
                            SizedBox(width: 6),
                            Text('Page Curl'),
                          ],
                        ),
                        selected: settings.pageTurnAnimation == PageTurnAnimationType.curl,
                        selectedColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                        labelStyle: TextStyle(
                          color: settings.pageTurnAnimation == PageTurnAnimationType.curl
                              ? Colors.white
                              : currentTheme.textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        onSelected: (_) => controller.setPageTurnAnimation(PageTurnAnimationType.curl),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.view_carousel_rounded, size: 16),
                            SizedBox(width: 6),
                            Text('Slide & Shadow'),
                          ],
                        ),
                        selected: settings.pageTurnAnimation == PageTurnAnimationType.slideWithShadow,
                        selectedColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                        labelStyle: TextStyle(
                          color: settings.pageTurnAnimation == PageTurnAnimationType.slideWithShadow
                              ? Colors.white
                              : currentTheme.textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        onSelected: (_) => controller.setPageTurnAnimation(PageTurnAnimationType.slideWithShadow),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Quiet Page-Flip Sound & Haptics',
                    style: TextStyle(color: currentTheme.textColor, fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    'Crisp tactile paper flick feeling when turning pages.',
                    style: TextStyle(color: currentTheme.textColor.withAlpha(150), fontSize: 12),
                  ),
                  value: settings.enablePageTurnSound,
                  activeTrackColor: isDark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
                  onChanged: (val) => controller.togglePageTurnSound(val),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, ReaderThemeOption theme) {
    return Text(
      title,
      style: TextStyle(
        color: theme.brightness == Brightness.dark ? const Color(0xFFC67D26) : const Color(0xFF6B4226),
        fontWeight: FontWeight.bold,
        fontSize: 13,
        letterSpacing: 0.5,
      ),
    );
  }
}
