import '../../../../core/theme/reader_theme.dart';

enum PageTurnAnimationType {
  slideWithShadow,
  curl,
}

class PaperFeelSettings {
  final ReaderThemeMode themeMode;
  final bool enablePaperTexture;
  final double paperTextureOpacity;
  final bool enableBookSpineShadow;
  final bool enablePageStackEffect;
  final PageTurnAnimationType pageTurnAnimation;
  final bool enablePageTurnSound;
  final double readerBrightness;
  final bool autoWarmLight;
  final double warmLightIntensity;

  const PaperFeelSettings({
    this.themeMode = ReaderThemeMode.paper,
    this.enablePaperTexture = true,
    this.paperTextureOpacity = 0.04,
    this.enableBookSpineShadow = true,
    this.enablePageStackEffect = true,
    this.pageTurnAnimation = PageTurnAnimationType.slideWithShadow,
    this.enablePageTurnSound = true,
    this.readerBrightness = 1.0,
    this.autoWarmLight = true,
    this.warmLightIntensity = 0.65,
  });

  /// Calculates whether auto warm light should currently be active and at what factor (0.0 to 1.0).
  double getCurrentWarmthFactor() {
    if (!autoWarmLight) return 0.0;
    final now = DateTime.now();
    final hour = now.hour + (now.minute / 60.0);

    // Sunset transition: 18:00 (6:00 PM) to 21:00 (9:00 PM) -> 0.0 to 1.0
    // Night: 21:00 to 05:30 -> 1.0
    // Sunrise transition: 05:30 to 07:30 -> 1.0 down to 0.0
    // Day: 07:30 to 18:00 -> 0.0
    if (hour >= 18.0 && hour < 21.0) {
      return (hour - 18.0) / 3.0; // gradual fade in
    } else if (hour >= 21.0 || hour < 5.5) {
      return 1.0; // peak warm light at night
    } else if (hour >= 5.5 && hour < 7.5) {
      return 1.0 - ((hour - 5.5) / 2.0); // gradual sunrise fade out
    } else {
      return 0.0; // daytime
    }
  }

  PaperFeelSettings copyWith({
    ReaderThemeMode? themeMode,
    bool? enablePaperTexture,
    double? paperTextureOpacity,
    bool? enableBookSpineShadow,
    bool? enablePageStackEffect,
    PageTurnAnimationType? pageTurnAnimation,
    bool? enablePageTurnSound,
    double? readerBrightness,
    bool? autoWarmLight,
    double? warmLightIntensity,
  }) {
    return PaperFeelSettings(
      themeMode: themeMode ?? this.themeMode,
      enablePaperTexture: enablePaperTexture ?? this.enablePaperTexture,
      paperTextureOpacity: paperTextureOpacity ?? this.paperTextureOpacity,
      enableBookSpineShadow: enableBookSpineShadow ?? this.enableBookSpineShadow,
      enablePageStackEffect: enablePageStackEffect ?? this.enablePageStackEffect,
      pageTurnAnimation: pageTurnAnimation ?? this.pageTurnAnimation,
      enablePageTurnSound: enablePageTurnSound ?? this.enablePageTurnSound,
      readerBrightness: readerBrightness ?? this.readerBrightness,
      autoWarmLight: autoWarmLight ?? this.autoWarmLight,
      warmLightIntensity: warmLightIntensity ?? this.warmLightIntensity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'themeMode': themeMode.index,
      'enablePaperTexture': enablePaperTexture,
      'paperTextureOpacity': paperTextureOpacity,
      'enableBookSpineShadow': enableBookSpineShadow,
      'enablePageStackEffect': enablePageStackEffect,
      'pageTurnAnimation': pageTurnAnimation.index,
      'enablePageTurnSound': enablePageTurnSound,
      'readerBrightness': readerBrightness,
      'autoWarmLight': autoWarmLight,
      'warmLightIntensity': warmLightIntensity,
    };
  }

  factory PaperFeelSettings.fromMap(Map<dynamic, dynamic> map) {
    final themeIdx = (map['themeMode'] as num?)?.toInt() ?? 0;
    final animIdx = (map['pageTurnAnimation'] as num?)?.toInt() ?? 0;

    return PaperFeelSettings(
      themeMode: ReaderThemeMode.values[themeIdx.clamp(0, ReaderThemeMode.values.length - 1)],
      enablePaperTexture: map['enablePaperTexture'] as bool? ?? true,
      paperTextureOpacity: (map['paperTextureOpacity'] as num?)?.toDouble() ?? 0.04,
      enableBookSpineShadow: map['enableBookSpineShadow'] as bool? ?? true,
      enablePageStackEffect: map['enablePageStackEffect'] as bool? ?? true,
      pageTurnAnimation: PageTurnAnimationType.values[animIdx.clamp(0, PageTurnAnimationType.values.length - 1)],
      enablePageTurnSound: map['enablePageTurnSound'] as bool? ?? true,
      readerBrightness: (map['readerBrightness'] as num?)?.toDouble() ?? 1.0,
      autoWarmLight: map['autoWarmLight'] as bool? ?? true,
      warmLightIntensity: (map['warmLightIntensity'] as num?)?.toDouble() ?? 0.65,
    );
  }
}
