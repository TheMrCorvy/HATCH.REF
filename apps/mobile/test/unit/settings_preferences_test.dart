import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/state/settings_notifier.dart';

void main() {
  test(
      'invalid preferences fall back individually without discarding valid values',
      () {
    final restored = SettingsState.fromJson(const {
      'audioGain': 'loud',
      'isMuted': true,
      'osLuminance': 101,
      'refreshRateHz': 42,
      'bootMessage': false,
      'activePaletteId': 'custom'
    });
    expect(
        restored.toJson(),
        const SettingsState(
                isMuted: true, osLuminance: 100, activePaletteId: 'custom')
            .toJson());
  });
  test('supported refresh rates and custom preferences round trip', () {
    for (final rate in [15, 30, 60]) {
      final saved =
          SettingsState(refreshRateHz: rate, audioGain: 0, bootMessage: 'HELLO')
              .toJson();
      expect(SettingsState.fromJson(saved).toJson(), saved);
    }
  });
  test('boot preset comparisons use the saved text', () {
    expect(SettingsState.normalizeBootMessage('  Ready '), 'READY');
  });
}
