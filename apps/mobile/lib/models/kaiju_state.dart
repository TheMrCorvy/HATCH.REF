import 'package:flutter/foundation.dart';
import 'saved_fields.dart';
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
  final String groupId;
  final String kaijuType;
  final String nickname;
  final int hunger;
  final int energy;
  final int happiness;
  final Map<String, int> extendedStats;
  final Map<String, bool> statusFlags;
  final int ageInDays;
  final AgePhase agePhase;
  final String currentActionState;
  final String activeScenarioId;
  final DateTime lastInteractionTimestamp;
  final int actionRevision;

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
    this.actionRevision = 0,
  });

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
    int? actionRevision,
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
      actionRevision: actionRevision ?? this.actionRevision,
    );
  }

  Map<String, Object?> toJson() {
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

  static bool hasRequiredFields(Map<String, Object?> json) =>
      json['id'] is String &&
      json['kaijuType'] is String &&
      json['nickname'] is String;

  factory KaijuInstance.fromJson(Map<String, Object?> json) {
    final rawExt = json['extendedStats'];
    final rawFlags = json['statusFlags'];
    return KaijuInstance(
      id: json['id'] as String,
      groupId: (json.text('groupId')) ?? 'solo_local',
      kaijuType: json['kaijuType'] as String,
      nickname: json['nickname'] as String,
      hunger: (json.integer('hunger') ?? 80).clamp(0, 100),
      energy: (json.integer('energy') ?? 80).clamp(0, 100),
      happiness: (json.integer('happiness') ?? 80).clamp(0, 100),
      extendedStats: rawExt is Map<String, Object?>
          ? Map<String, int>.unmodifiable({
              for (final entry in rawExt.entries)
                if (entry.value case final num value when value.isFinite)
                  entry.key: value.toInt(),
            })
          : const {},
      statusFlags: rawFlags is Map<String, Object?>
          ? Map<String, bool>.unmodifiable({
              for (final entry in rawFlags.entries)
                if (entry.value case final bool value) entry.key: value,
            })
          : const {},
      ageInDays: json.integer('ageInDays') ?? 1,
      agePhase:
          AgePhaseName.fromString(json.text('agePhase')) ?? AgePhase.child,
      currentActionState: (json.text('currentActionState')) ?? 'idle',
      activeScenarioId: (json.text('activeScenarioId')) ?? 'default_room',
      lastInteractionTimestamp: DateTime.tryParse(
            (json.text('lastInteractionTimestamp')) ?? '',
          ) ??
          DateTime.now(),
    );
  }
}
