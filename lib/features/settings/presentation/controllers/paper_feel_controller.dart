import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/storage/hive_service.dart';
import '../../../../core/theme/reader_theme.dart';
import '../../data/models/paper_feel_settings.dart';

final paperFeelControllerProvider = NotifierProvider<PaperFeelController, PaperFeelSettings>(() {
  return PaperFeelController();
});

class PaperFeelController extends Notifier<PaperFeelSettings> {
  static const String _storageKey = 'paper_feel_settings';

  @override
  PaperFeelSettings build() {
    final box = HiveService.settingsBox;
    final data = box.get(_storageKey);
    if (data is Map) {
      return PaperFeelSettings.fromMap(data);
    }
    return const PaperFeelSettings();
  }

  Future<void> _update(PaperFeelSettings updated) async {
    state = updated;
    final box = HiveService.settingsBox;
    await box.put(_storageKey, updated.toMap());
  }

  Future<void> setThemeMode(ReaderThemeMode mode) async {
    await _update(state.copyWith(themeMode: mode));
  }

  Future<void> togglePaperTexture(bool enabled) async {
    await _update(state.copyWith(enablePaperTexture: enabled));
  }

  Future<void> setPaperTextureOpacity(double opacity) async {
    await _update(state.copyWith(paperTextureOpacity: opacity.clamp(0.01, 0.15)));
  }

  Future<void> toggleBookSpineShadow(bool enabled) async {
    await _update(state.copyWith(enableBookSpineShadow: enabled));
  }

  Future<void> togglePageStackEffect(bool enabled) async {
    await _update(state.copyWith(enablePageStackEffect: enabled));
  }

  Future<void> setPageTurnAnimation(PageTurnAnimationType type) async {
    await _update(state.copyWith(pageTurnAnimation: type));
  }

  Future<void> togglePageTurnSound(bool enabled) async {
    await _update(state.copyWith(enablePageTurnSound: enabled));
  }

  Future<void> setReaderBrightness(double brightness) async {
    await _update(state.copyWith(readerBrightness: brightness.clamp(0.05, 1.0)));
  }

  Future<void> toggleAutoWarmLight(bool enabled) async {
    await _update(state.copyWith(autoWarmLight: enabled));
  }

  Future<void> setWarmLightIntensity(double intensity) async {
    await _update(state.copyWith(warmLightIntensity: intensity.clamp(0.0, 1.0)));
  }
}
