import 'package:flutter/foundation.dart';
import 'saved_fields.dart';
import '../core/naming/legacy_companion.dart';
import 'age_phase.dart';
import 'identifiers.dart';
import 'core_stats.dart';
import 'decay_progress.dart';

enum MoodState { ecstatic, content, hungry, exhausted, bored }

@immutable
class KaijuInstance {
  final KaijuId id;
  final GroupId groupId;
  final KaijuTypeKey kaijuType;
  final String nickname;
  final CoreStats stats;
  int get hunger => stats.hunger;
  int get energy => stats.energy;
  int get happiness => stats.happiness;
  final Map<String, int> extendedStats;
  final Map<String, bool> statusFlags;
  final int ageInDays;
  final AgePhase agePhase;
  final String currentActionState;
  final ScenarioKey activeScenarioId;
  final DateTime lastInteractionTimestamp;
  final DecayProgress decayProgress;
  final int actionRevision;
  final DateTime? sleepCheckpoint;

  KaijuInstance({
    required this.id,
    this.groupId = const GroupId('solo_local'),
    required this.kaijuType,
    required this.nickname,
    int hunger = 80,
    int energy = 80,
    int happiness = 80,
    Map<String, int> extendedStats = const {},
    Map<String, bool> statusFlags = const {},
    this.ageInDays = 1,
    this.agePhase = AgePhase.child,
    this.currentActionState = 'idle',
    this.activeScenarioId = const ScenarioKey('main_room'),
    required this.lastInteractionTimestamp,
    this.decayProgress = const DecayProgress(),
    this.actionRevision = 0,
    this.sleepCheckpoint,
  }) : stats = CoreStats(hunger: hunger, energy: energy, happiness: happiness),
       extendedStats = Map.unmodifiable(extendedStats),
       statusFlags = Map.unmodifiable(statusFlags);

  bool get isSleeping => currentActionState == 'sleeping';

  MoodState get mood {
    if (energy < 20) return MoodState.exhausted;
    if (hunger < 30) return MoodState.hungry;
    if (happiness < 30) return MoodState.bored;
    if (happiness >= 85 && hunger >= 70) return MoodState.ecstatic;
    return MoodState.content;
  }

  String get moodLogMessage {
    if (isSleeping) return '$nickname is sleeping.';
    switch (mood) {
      case MoodState.ecstatic:
        return '$nickname rumbles happily.';
      case MoodState.hungry:
        return '$nickname is hungry. Time for a meal!';
      case MoodState.exhausted:
        return '$nickname is tired and needs sleep.';
      case MoodState.bored:
        return '$nickname is bored. Time to play!';
      case MoodState.content:
        return '$nickname is calmly watching the city.';
    }
  }

  KaijuInstance copyWith({
    KaijuId? id,
    GroupId? groupId,
    KaijuTypeKey? kaijuType,
    String? nickname,
    int? hunger,
    int? energy,
    int? happiness,
    Map<String, int>? extendedStats,
    Map<String, bool>? statusFlags,
    int? ageInDays,
    AgePhase? agePhase,
    String? currentActionState,
    ScenarioKey? activeScenarioId,
    DateTime? lastInteractionTimestamp,
    DecayProgress? decayProgress,
    int? actionRevision,
    DateTime? sleepCheckpoint,
  }) {
    return KaijuInstance(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      kaijuType: kaijuType ?? this.kaijuType,
      nickname: nickname ?? this.nickname,
      hunger: hunger ?? this.hunger,
      energy: energy ?? this.energy,
      happiness: happiness ?? this.happiness,
      extendedStats: extendedStats ?? this.extendedStats,
      statusFlags: statusFlags ?? this.statusFlags,
      ageInDays: ageInDays ?? this.ageInDays,
      agePhase: agePhase ?? this.agePhase,
      currentActionState: currentActionState ?? this.currentActionState,
      activeScenarioId: activeScenarioId ?? this.activeScenarioId,
      lastInteractionTimestamp:
          lastInteractionTimestamp ?? this.lastInteractionTimestamp,
      decayProgress: decayProgress ?? this.decayProgress,
      actionRevision: actionRevision ?? this.actionRevision,
      sleepCheckpoint:
          (currentActionState ?? this.currentActionState) == 'sleeping'
              ? sleepCheckpoint ?? this.sleepCheckpoint
              : null,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id.value,
      'groupId': groupId.value,
      'kaijuType': kaijuType.value,
      'nickname': nickname,
      'hunger': hunger,
      'energy': energy,
      'happiness': happiness,
      'extendedStats': extendedStats,
      'statusFlags': statusFlags,
      'ageInDays': ageInDays,
      'agePhase': agePhase.name,
      'currentActionState': currentActionState,
      if (isSleeping && sleepCheckpoint != null)
        'sleepCheckpoint': sleepCheckpoint!.toUtc().toIso8601String(),
      'activeScenarioId': activeScenarioId.value,
      'lastInteractionTimestamp': lastInteractionTimestamp.toIso8601String(),
      if (!decayProgress.isEmpty) 'decayProgress': decayProgress.toJson(),
    };
  }

  static bool hasRequiredFields(Map<String, Object?> json) =>
      json['id'] is String &&
      json['kaijuType'] is String &&
      json['nickname'] is String;

  factory KaijuInstance.fromJson(
    Map<String, Object?> json, {
    required DateTime now,
  }) {
    final rawExt = json['extendedStats'];
    final rawFlags = json['statusFlags'];
    return KaijuInstance(
      id: KaijuId(json['id'] as String),
      groupId: GroupId(json.text('groupId') ?? 'solo_local'),
      kaijuType: KaijuTypeKey(restoreType(json['kaijuType'] as String)),
      nickname: restoreNickname(json['nickname'] as String),
      hunger: (json.integer('hunger') ?? 80).clamp(0, 100),
      energy: (json.integer('energy') ?? 80).clamp(0, 100),
      happiness: (json.integer('happiness') ?? 80).clamp(0, 100),
      extendedStats:
          rawExt is Map<String, Object?>
              ? Map<String, int>.unmodifiable({
                for (final entry in rawExt.entries)
                  if (entry.value case final num value when value.isFinite)
                    entry.key: value.toInt(),
              })
              : const {},
      statusFlags:
          rawFlags is Map<String, Object?>
              ? Map<String, bool>.unmodifiable({
                for (final entry in rawFlags.entries)
                  if (entry.value case final bool value) entry.key: value,
              })
              : const {},
      ageInDays: json.integer('ageInDays') ?? 1,
      agePhase:
          AgePhaseName.fromString(json.text('agePhase')) ?? AgePhase.child,
      currentActionState: json.text('currentActionState') ?? 'idle',
      sleepCheckpoint: DateTime.tryParse(json.text('sleepCheckpoint') ?? ''),
      decayProgress: DecayProgress.fromJson(json['decayProgress']),
      activeScenarioId: ScenarioKey(switch (json.text('activeScenarioId')) {
        null || 'default_room' => 'main_room',
        final value => value,
      }),
      lastInteractionTimestamp:
          DateTime.tryParse((json.text('lastInteractionTimestamp')) ?? '') ??
          now,
    );
  }
}
