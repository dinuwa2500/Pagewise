import 'package:flutter/material.dart';

enum ReaderThemeMode {
  paper,
  sepia,
  night,
  classicWhite,
}

class ReaderThemeOption {
  final ReaderThemeMode mode;
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color toolbarColor;
  final Color toolbarTextColor;
  final Brightness brightness;
  final List<double>? colorMatrix;

  const ReaderThemeOption({
    required this.mode,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.toolbarColor,
    required this.toolbarTextColor,
    required this.brightness,
    this.colorMatrix,
  });

  ColorFilter? get colorFilter {
    if (colorMatrix == null) return null;
    return ColorFilter.matrix(colorMatrix!);
  }

  static const List<ReaderThemeOption> presets = [
    // Paper (cream #FBF7EE)
    ReaderThemeOption(
      mode: ReaderThemeMode.paper,
      label: 'Paper',
      backgroundColor: Color(0xFFFBF7EE),
      textColor: Color(0xFF2A231C),
      toolbarColor: Color(0xFFF3ECE0),
      toolbarTextColor: Color(0xFF2A231C),
      brightness: Brightness.light,
      colorMatrix: [
        0.984, 0.0,   0.0,   0.0, 0.0,
        0.0,   0.968, 0.0,   0.0, 0.0,
        0.0,   0.0,   0.933, 0.0, 0.0,
        0.0,   0.0,   0.0,   1.0, 0.0,
      ],
    ),

    // Sepia (#F4ECD8)
    ReaderThemeOption(
      mode: ReaderThemeMode.sepia,
      label: 'Sepia',
      backgroundColor: Color(0xFFF4ECD8),
      textColor: Color(0xFF38291E),
      toolbarColor: Color(0xFFE8DDC4),
      toolbarTextColor: Color(0xFF38291E),
      brightness: Brightness.light,
      colorMatrix: [
        0.232, 0.455, 0.088, 0.0, 46.0,
        0.237, 0.465, 0.090, 0.0, 34.0,
        0.225, 0.442, 0.086, 0.0, 24.0,
        0.0,   0.0,   0.0,   1.0, 0.0,
      ],
    ),

    // Night (dark warm gray with dimmed white, not pure black/white)
    ReaderThemeOption(
      mode: ReaderThemeMode.night,
      label: 'Night',
      backgroundColor: Color(0xFF1E1C1A),
      textColor: Color(0xFFD6D0C5),
      toolbarColor: Color(0xFF282522),
      toolbarTextColor: Color(0xFFD6D0C5),
      brightness: Brightness.dark,
      colorMatrix: [
        -0.216, -0.424, -0.082, 0.0, 214.0,
        -0.211, -0.414, -0.081, 0.0, 208.0,
        -0.201, -0.394, -0.076, 0.0, 197.0,
         0.0,    0.0,    0.0,   1.0,   0.0,
      ],
    ),

    // Classic White (#FFFFFF)
    ReaderThemeOption(
      mode: ReaderThemeMode.classicWhite,
      label: 'White',
      backgroundColor: Color(0xFFFFFFFF),
      textColor: Color(0xFF111111),
      toolbarColor: Color(0xFFF2F2F2),
      toolbarTextColor: Color(0xFF111111),
      brightness: Brightness.light,
      colorMatrix: null,
    ),
  ];

  static ReaderThemeOption getByMode(ReaderThemeMode mode) {
    return presets.firstWhere((preset) => preset.mode == mode, orElse: () => presets[0]);
  }
}
