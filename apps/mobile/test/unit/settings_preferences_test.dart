import 'package:tamagotchi_mobile/models/identifiers.dart';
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
        'roomOffsetMs': -1,
        'refreshRateHz': 42,
        'bootMessage': false,
        'activePaletteId': 'custom',
      });
      expect(
        restored.toJson(),
        const SettingsState(
          isMuted: true,
          activePaletteId: PaletteId('custom'),
        ).toJson(),
      );
    },
  );
  test(
    'room offset and custom preferences round trip without obsolete controls',
    () {
      final saved =
          SettingsState(
            roomOffsetMs: RoomOffset(7200000),
            audioGain: 0,
            bootMessage: 'HELLO',
          ).toJson();
      expect(
        SettingsState.fromJson({
          ...saved,
          'refreshRateHz': 30,
          'osLuminance': 50,
        }).toJson(),
        saved,
      );
      expect(saved.keys, isNot(contains('refreshRateHz')));
      expect(saved.keys, isNot(contains('osLuminance')));
    },
  );
  test('legacy presets become readable, custom messages keep their case', () {
    final legacy = SettingsState.fromJson(const {
      'bootMessage': 'INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.',
    });
    expect(legacy.bootMessage, const SettingsState().bootMessage);
    expect(
      SettingsState.fromJson(const {'bootMessage': 'Hi NASA'}).bootMessage,
      'Hi NASA',
    );
  });

  test('boot preset comparisons use the saved text', () {
    expect(SettingsState.normalizeBootMessage('  Ready '), 'Ready');
  });
}
