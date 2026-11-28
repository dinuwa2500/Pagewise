import '../../../../core/theme/reader_theme.dart';

class SettingsModel {
  final ReaderThemeMode defaultThemeMode;
  final bool keepScreenAwake;
  final bool showPageNumbers;
  final bool enablePagingTapZones;

  const SettingsModel({
    this.defaultThemeMode = ReaderThemeMode.paper,
    this.keepScreenAwake = true,
    this.showPageNumbers = true,
    this.enablePagingTapZones = true,
  });

  SettingsModel copyWith({
    ReaderThemeMode? defaultThemeMode,
    bool? keepScreenAwake,
    bool? showPageNumbers,
    bool? enablePagingTapZones,
  }) {
    return SettingsModel(
      defaultThemeMode: defaultThemeMode ?? this.defaultThemeMode,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      showPageNumbers: showPageNumbers ?? this.showPageNumbers,
      enablePagingTapZones: enablePagingTapZones ?? this.enablePagingTapZones,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'defaultThemeMode': defaultThemeMode.index,
      'keepScreenAwake': keepScreenAwake,
      'showPageNumbers': showPageNumbers,
      'enablePagingTapZones': enablePagingTapZones,
    };
  }

  factory SettingsModel.fromMap(Map<dynamic, dynamic> map) {
    final themeIndex = (map['defaultThemeMode'] as num?)?.toInt() ?? 0;
    return SettingsModel(
      defaultThemeMode: ReaderThemeMode.values[themeIndex.clamp(0, ReaderThemeMode.values.length - 1)],
      keepScreenAwake: map['keepScreenAwake'] as bool? ?? true,
      showPageNumbers: map['showPageNumbers'] as bool? ?? true,
      enablePagingTapZones: map['enablePagingTapZones'] as bool? ?? true,
    );
  }
}
