import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/room_lighting.dart';

void main() {
  test('sun and moon move across the skyline and night darkens the scene', () {
    final morning = RoomLighting.at(8 * 60);
    final noon = RoomLighting.at(12 * 60);
    final evening = RoomLighting.at(16 * 60);
    final night = RoomLighting.at(22 * 60);
    final midnight = RoomLighting.at(0);
    expect(morning.isDay, isTrue);
    expect(noon.x, inExclusiveRange(morning.x, evening.x));
    expect(noon.y, lessThan(morning.y));
    expect(night.isDay, isFalse);
    expect(night.x, lessThan(midnight.x));
    expect(midnight.bias, lessThan(noon.bias));
    expect(midnight.tone(59, 80), isNot(noon.tone(59, 80)));
    expect(RoomLighting.at(1439).x, closeTo(midnight.x, 1));
    expect(RoomLighting.at(8 * 60, sunrise: 540).isDay, isFalse);
    expect(RoomLighting.at(8 * 60, sunrise: 1400).isDay, isTrue);
  });
}
