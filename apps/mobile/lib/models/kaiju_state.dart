import 'package:flutter/foundation.dart';
import 'age_phase.dart';

enum MoodState {
  ecstatic,
  content,
  hungry,
  exhausted,
  bored,
}

@immutable
class KaijuInstance {
  final String id;
  final String groupId; // 'solo_local' during offline PoC
  final String kaijuType; // 'godzilla' | 'cyber_godzilla'
  final String nickname;
  final int hunger; // 0 - 100 (PoC core stat)
  final int energy; // 0 - 100 (PoC core stat)
  final int happiness; // 0 - 100 (PoC core stat)
  final Map<String, int> extendedStats;
  final Map<String, bool> statusFlags;
  final int ageInDays;
  final AgePhase agePhase;
  final String currentActionState; // 'idle' | 'eating' | 'sleeping' | 'playing'
  final String activeScenarioId; // 'default_room'
  final DateTime lastInteractionTimestamp;

  const KaijuInstance({
    required this.id,
    this.groupId = 'solo_local',
    required this.kaijuType,
    required this.nickname,
    this.hunger = 80,
    this.energy = 80,
    this.happiness = 80,
    this.extendedStats = const {},
    this.statusFlags = const {},
    this.ageInDays = 1,
    this.agePhase = AgePhase.child,
    this.currentActionState = 'idle',
    this.activeScenarioId = 'default_room',
    required this.lastInteractionTimestamp,
  });

  /// Derives mood state per `Documentation/GameDesign/01-game-design-document.md § 3`.
  MoodState get mood {
    if (energy < 20) return MoodState.exhausted;
    if (hunger < 30) return MoodState.hungry;
    if (happiness < 30) return MoodState.bored;
    if (happiness >= 85 && hunger >= 70) return MoodState.ecstatic;
    return MoodState.content;
  }

  String get moodLogMessage {
    switch (mood) {
      case MoodState.ecstatic:
        return '[MOOD] $nickname emits a resonant sub-bass rumble of pure affection!';
      case MoodState.hungry:
        return '[WARNING] Caloric reserves depleted! Feed $nickname a ball of humans soon.';
      case MoodState.exhausted:
        return '[WARNING] Atomic reactor depleted. $nickname requires rest/dormancy.';
      case MoodState.bored:
        return '[WARNING] Destructive restlessness detected. Play with $nickname!';
      case MoodState.content:
        return '[MOOD] Reactor stable. $nickname is calm and observant.';
    }
  }

  KaijuInstance copyWith({
    String? id,
    String? groupId,
    String? kaijuType,
    String? nickname,
    int? hunger,
    int? energy,
    int? happiness,
    Map<String, int>? extendedStats,
    Map<String, bool>? statusFlags,
    int? ageInDays,
    AgePhase? agePhase,
    String? currentActionState,
    String? activeScenarioId,
    DateTime? lastInteractionTimestamp,
  }) {
    return KaijuInstance(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      kaijuType: kaijuType ?? this.kaijuType,
      nickname: nickname ?? this.nickname,
      hunger: (hunger ?? this.hunger).clamp(0, 100),
      energy: (energy ?? this.energy).clamp(0, 100),
      happiness: (happiness ?? this.happiness).clamp(0, 100),
      extendedStats: extendedStats ?? this.extendedStats,
      statusFlags: statusFlags ?? this.statusFlags,
      ageInDays: ageInDays ?? this.ageInDays,
      agePhase: agePhase ?? this.agePhase,
      currentActionState: currentActionState ?? this.currentActionState,
      activeScenarioId: activeScenarioId ?? this.activeScenarioId,
      lastInteractionTimestamp:
          lastInteractionTimestamp ?? this.lastInteractionTimestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'kaijuType': kaijuType,
      'nickname': nickname,
      'hunger': hunger,
      'energy': energy,
      'happiness': happiness,
      'extendedStats': extendedStats,
      'statusFlags': statusFlags,
      'ageInDays': ageInDays,
      'agePhase': agePhase.name,
      'currentActionState': currentActionState,
      'activeScenarioId': activeScenarioId,
      'lastInteractionTimestamp': lastInteractionTimestamp.toIso8601String(),
    };
  }

  factory KaijuInstance.fromJson(Map<String, dynamic> json) {
    final rawExt = json['extendedStats'] as Map?;
    final rawFlags = json['statusFlags'] as Map?;
    return KaijuInstance(
      id: json['id'] as String,
      groupId: (json['groupId'] as String?) ?? 'solo_local',
      kaijuType: json['kaijuType'] as String,
      nickname: json['nickname'] as String,
      hunger: ((json['hunger'] as num?)?.toInt() ?? 80).clamp(0, 100),
      energy: ((json['energy'] as num?)?.toInt() ?? 80).clamp(0, 100),
      happiness: ((json['happiness'] as num?)?.toInt() ?? 80).clamp(0, 100),
      extendedStats: rawExt != null
          ? rawExt.map((k, v) => MapEntry(k.toString(), (v as num).toInt()))
          : const {},
      statusFlags: rawFlags != null
          ? rawFlags.map((k, v) => MapEntry(k.toString(), v == true))
          : const {},
      ageInDays: (json['ageInDays'] as num?)?.toInt() ?? 1,
      agePhase: AgePhaseName.fromString(json['agePhase'] as String?) ??
          AgePhase.child,
      currentActionState: (json['currentActionState'] as String?) ?? 'idle',
      activeScenarioId: (json['activeScenarioId'] as String?) ?? 'default_room',
      lastInteractionTimestamp: DateTime.tryParse(
            (json['lastInteractionTimestamp'] as String?) ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
