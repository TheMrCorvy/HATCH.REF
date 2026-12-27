import 'package:flutter_test/flutter_test.dart';
import 'package:tamagotchi_mobile/core/sprite_engine/sleep_motion.dart';
import 'package:tamagotchi_mobile/plugins/models/sleep_config.dart';

void main() {
  test(
    'missed frames advance sleep without rewinding or interrupting wake',
    () {
      final motion = SleepMotion(const SleepConfig())..begin();
      motion.catchUp(const Duration(milliseconds: 450));
      final curled = motion.pose.curl;
      expect(curled, inExclusiveRange(0, 1));
      motion.catchUp(const Duration(seconds: 2));
      expect(motion.pose.curl, curled);
      motion.catchUp(const Duration(seconds: -4));
      expect(motion.resting, isTrue);
      motion.wake();
      motion.advance(0.3);
      motion.catchUp(Duration.zero);
      expect(motion.waking, isTrue);
      expect(motion.pose.curl, inExclusiveRange(0, 1));
    },
  );

  test('climbs before tucking and opens up before leaving the bed', () {
    final motion = SleepMotion(const SleepConfig())..begin();
    motion.advance(0.5);
    expect(motion.pose.phase, isPositive);
    expect(motion.pose.curl, 0);
    motion.advance(1);
    expect(motion.pose.y, isNegative);
    motion.advance(1.2);
    expect(motion.pose.approach, 1);
    expect(motion.pose.curl, inExclusiveRange(0, 1));
    motion.advance(180);
    expect(motion.resting, isTrue);
    expect(motion.pose.curl, 1);
    motion.wake();
    motion.advance(0.4);
    expect(motion.pose.curl, inExclusiveRange(0, 1));
    expect(motion.pose.approach, 1);
    motion.advance(.5);
    expect(motion.pose.curl, 0);
    expect(motion.pose.approach, inExclusiveRange(0, 1));
    motion.advance(.9);
    expect(motion.pose.approach, 0);
    expect(motion.waking, isFalse);
  });

  test('waking during entry retraces only completed steps', () {
    final motion =
        SleepMotion(const SleepConfig())
          ..begin()
          ..advance(1.4);
    final start = motion.pose;
    motion.wake();
    expect(motion.pose.phase, start.phase);
    motion.advance(.25);
    expect(motion.pose.phase, lessThan(start.phase));
    expect(motion.pose.curl, 0);
  });
}
