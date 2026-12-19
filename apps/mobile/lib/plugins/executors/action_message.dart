import '../../models/kaiju_state.dart';

String actionMessage(
  String template,
  KaijuInstance kaiju, {
  required int hungerDelta,
  required int energyDelta,
  required int happinessDelta,
}) {
  final changes = <String>[];
  void add(String name, int current, int delta) {
    if (delta == 0) return;
    final actual = (current + delta).clamp(0, 100) - current;
    final sign = actual > 0 ? '+' : '';
    changes.add('$name $sign$actual%');
  }

  if (template.contains('{changes}')) {
    add('Fullness', kaiju.hunger, hungerDelta);
    add('Energy', kaiju.energy, energyDelta);
    add('Joy', kaiju.happiness, happinessDelta);
  }
  return template
      .replaceAll('{changes}', changes.isEmpty ? '' : '${changes.join(', ')}.')
      .replaceAll('{nickname}', kaiju.nickname);
}
