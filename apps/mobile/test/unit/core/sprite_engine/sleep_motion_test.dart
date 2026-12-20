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

  test('walks both ways, curls up, rests indefinitely and rises', () {
    final motion = SleepMotion(const SleepConfig())..begin();
    motion.advance(0.5);
    expect(motion.pose.x, lessThan(-30));
    expect(motion.pose.stride, isNonZero);
    motion.advance(0.6);
    expect(motion.pose.right, isTrue);
    motion.advance(0.5);
    expect(motion.pose.x, greaterThan(30));
    motion.advance(1.1);
    expect(motion.pose.curl, inExclusiveRange(0, 1));
    motion.advance(180);
    expect(motion.resting, isTrue);
    expect(motion.pose.curl, 1);
    motion.wake();
    motion.advance(0.4);
    expect(motion.pose.curl, inExclusiveRange(0, 1));
    motion.advance(0.5);
    expect(motion.pose.curl, closeTo(0.5, 0.001));
    expect(motion.pose.approach, closeTo(0.5, 0.001));
    motion.advance(0.9);
    expect(motion.pose.approach, 0);
    expect(motion.pose.curl, 0);
    expect(motion.waking, isFalse);
  });
}
