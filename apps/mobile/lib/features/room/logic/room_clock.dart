import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/settings_notifier.dart';
import '../../../state/wall_clock.dart';

class RoomClock {
  static const _day = Duration.millisecondsPerDay;
  static const _minute = Duration.millisecondsPerMinute;
  final int _time;

  RoomClock.at(DateTime now, RoomOffset? offsetMs)
    : _time =
          (now.millisecondsSinceEpoch +
              (offsetMs?.milliseconds ?? now.timeZoneOffset.inMilliseconds)) %
          _day;

  static RoomOffset offsetFor(int percent, DateTime now) {
    final minute = (percent * Duration.minutesPerDay / 100).round().clamp(
      0,
      1439,
    );
    return RoomOffset((minute * _minute - now.millisecondsSinceEpoch) % _day);
  }

  int get minute => _time ~/ _minute;
  Duration get untilNextMinute =>
      Duration(milliseconds: _minute - _time % _minute);

  String get label {
    String digits(int n) => n.toString().padLeft(2, '0');
    return '${digits(minute ~/ 60)}:${digits(minute % 60)}';
  }

  int get percent => switch (minute) {
    0 => 0,
    1439 => 100,
    _ => (minute * 100 / Duration.minutesPerDay).round().clamp(1, 99),
  };

  int get previousStep => ((percent - 1) ~/ 10) * 10;
  int get nextStep => (percent ~/ 10 + 1) * 10;
}

extension RoomTimeControl on SettingsNotifier {
  void setRoomTime(int percent) =>
      setRoomOffset(RoomClock.offsetFor(percent, now()));
}

final roomClockProvider = Provider.autoDispose<RoomClock>((ref) {
  final offset = ref.watch(settingsProvider.select((s) => s.roomOffsetMs));
  final clock = RoomClock.at(ref.watch(wallClockProvider)(), offset);
  final timer = Timer(clock.untilNextMinute, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return clock;
});
