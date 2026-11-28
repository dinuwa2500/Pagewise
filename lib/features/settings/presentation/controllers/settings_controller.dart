import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../../core/theme/reader_theme.dart';
import '../../data/models/settings_model.dart';

final settingsControllerProvider = NotifierProvider<SettingsController, SettingsModel>(() {
  return SettingsController();
});

class SettingsController extends Notifier<SettingsModel> {
  static const String _settingsKey = 'user_settings';

  @override
  SettingsModel build() {
    final box = HiveService.settingsBox;
    final data = box.get(_settingsKey);
    if (data is Map) {
      return SettingsModel.fromMap(data);
    }
    return const SettingsModel();
  }

  Future<void> _saveSettings(SettingsModel settings) async {
    state = settings;
    final box = HiveService.settingsBox;
    await box.put(_settingsKey, settings.toMap());
  }

  Future<void> setDefaultTheme(ReaderThemeMode mode) async {
    await _saveSettings(state.copyWith(defaultThemeMode: mode));
  }

  Future<void> toggleKeepScreenAwake(bool value) async {
    await _saveSettings(state.copyWith(keepScreenAwake: value));
  }

  Future<void> toggleShowPageNumbers(bool value) async {
    await _saveSettings(state.copyWith(showPageNumbers: value));
  }

  Future<void> togglePagingTapZones(bool value) async {
    await _saveSettings(state.copyWith(enablePagingTapZones: value));
  }
}
