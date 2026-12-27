import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/plugins/city/city_frame.dart';

void main() {
  var now = Duration.zero;
  late CityTimeline city;
  setUp(() {
    now = Duration.zero;
    city = CityTimeline(5000, clock: () => now);
  });

  test('a canceled charge has no impact or delayed destruction', () {
    expect(city.sample('playing', 1, .29).damage, isNull);
    now = const Duration(seconds: 2);
    final next = city.sample('eating', 2, .35);
    expect(next.play, 0);
    expect(next.damage, isNull);
    expect(next.pan, CityFrame.plantPan);
  });

  test('one wave per revision, then timed repairs independent of care', () {
    final start = city.sample('playing', 1, .30).damage!;
    expect(start.intact(25), 1);
    now = const Duration(milliseconds: 430);
    final wave = city.sample('playing', 1, .44).damage!;
    expect(wave.intact(25), 0);
    expect(wave.intact(230), 1);
    now = const Duration(seconds: 1);
    final meal = city.sample('eating', 2, .1);
    expect(meal.play, 0);
    expect(meal.damage!.intact(230), 0);
    now = const Duration(milliseconds: 4300);
    final progress = city.sample('idle', 2, 0).damage!;
    expect(progress.repair, .5);
    expect(progress.intact(25), inExclusiveRange(0, 1));
    now = const Duration(milliseconds: 6800);
    expect(city.sample('idle', 2, 1).damage, isNull);
  });

  test('another impact can only destroy floors already built', () {
    city.sample('playing', 1, .30);
    now = const Duration(seconds: 4);
    final previous = city.sample('playing', 2, .29).damage!;
    final hit = city.sample('playing', 2, .30).damage!;
    for (final x in [17.0, 58.0, 191.0, 232.0]) {
      expect(hit.intact(x), previous.intact(x));
    }
    now += const Duration(seconds: 1);
    expect(city.sample('idle', 2, 0).damage!.intact(17), 0);
  });
}
