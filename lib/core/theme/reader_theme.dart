import 'package:flutter/material.dart';

enum ReaderThemeMode {
  paper,
  sepia,
  pureWhite,
  night,
  charcoal,
}

class ReaderThemeOption {
  final ReaderThemeMode mode;
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color toolbarColor;
  final Color toolbarTextColor;
  final Brightness brightness;

  const ReaderThemeOption({
    required this.mode,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.toolbarColor,
    required this.toolbarTextColor,
    required this.brightness,
  });

  static const List<ReaderThemeOption> presets = [
    ReaderThemeOption(
      mode: ReaderThemeMode.paper,
      label: 'Paper',
      backgroundColor: Color(0xFFF9F6F0),
      textColor: Color(0xFF2C241D),
      toolbarColor: Color(0xFFEFE8DB),
      toolbarTextColor: Color(0xFF2C241D),
      brightness: Brightness.light,
    ),
    ReaderThemeOption(
      mode: ReaderThemeMode.sepia,
      label: 'Sepia',
      backgroundColor: Color(0xFFF2E7D5),
      textColor: Color(0xFF382C22),
      toolbarColor: Color(0xFFE4D6BE),
      toolbarTextColor: Color(0xFF382C22),
      brightness: Brightness.light,
    ),
    ReaderThemeOption(
      mode: ReaderThemeMode.pureWhite,
      label: 'White',
      backgroundColor: Color(0xFFFFFFFF),
      textColor: Color(0xFF1A1A1A),
      toolbarColor: Color(0xFFF2F2F2),
      toolbarTextColor: Color(0xFF1A1A1A),
      brightness: Brightness.light,
    ),
    ReaderThemeOption(
      mode: ReaderThemeMode.night,
      label: 'Night',
      backgroundColor: Color(0xFF201D1A),
      textColor: Color(0xFFDED6CC),
      toolbarColor: Color(0xFF2A2622),
      toolbarTextColor: Color(0xFFDED6CC),
      brightness: Brightness.dark,
    ),
    ReaderThemeOption(
      mode: ReaderThemeMode.charcoal,
      label: 'OLED',
      backgroundColor: Color(0xFF0D0D0C),
      textColor: Color(0xFFD0CBC4),
      toolbarColor: Color(0xFF191816),
      toolbarTextColor: Color(0xFFD0CBC4),
      brightness: Brightness.dark,
    ),
  ];

  static ReaderThemeOption getByMode(ReaderThemeMode mode) {
    return presets.firstWhere((preset) => preset.mode == mode, orElse: () => presets[0]);
  }
}
