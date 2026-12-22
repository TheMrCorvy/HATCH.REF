import '../../models/core_stats.dart';

String actionMessage(
  String template,
  String nickname, {
  required StatDelta requested,
  required StatDelta actual,
}) {
  final changes = <String>[];
  void add(String name, int delta, int applied) {
    if (delta == 0) return;
    final sign = applied > 0 ? '+' : '';
    changes.add('$name $sign$applied%');
  }

  add('Fullness', requested.hunger, actual.hunger);
  add('Energy', requested.energy, actual.energy);
  add('Joy', requested.happiness, actual.happiness);
  return template
      .replaceAll('{changes}', changes.isEmpty ? '' : '${changes.join(', ')}.')
      .replaceAll('{nickname}', nickname);
}
