import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/features/room/logic/room_clock.dart';

void main() {
  final now = DateTime(2026, 10, 10, 7, 32, 47, 300);

  test('local default and adjustable room clock use minute boundaries', () {
    final local = RoomClock.at(now, null);
    expect(local.label, '07:32');
    expect(local.untilNextMinute, const Duration(milliseconds: 12700));
    for (final entry
        in {
          0: '00:00',
          10: '02:24',
          50: '12:00',
          90: '21:36',
          100: '23:59',
        }.entries) {
      final clock = RoomClock.at(now, RoomClock.offsetFor(entry.key, now));
      expect(clock.label, entry.value);
      expect(clock.percent, entry.key);
      expect(clock.untilNextMinute, const Duration(minutes: 1));
    }
  });

  test('the saved offset advances across midnight and offline days', () {
    final offset = RoomClock.offsetFor(100, now);
    final next = RoomClock.at(now.add(const Duration(minutes: 1)), offset);
    expect(next.label, '00:00');
    expect(next.nextStep, 10);
    expect(
      RoomClock.at(now.add(const Duration(days: 3, hours: 2)), offset).label,
      '01:59',
    );
  });
}
