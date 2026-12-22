import 'package:flutter/foundation.dart';
import 'saved_fields.dart';
import 'identifiers.dart';
import 'kaiju_state.dart';

@immutable
class GameState {
  final int credits;
  final List<KaijuInstance> ownedKaijus;

  final KaijuId? activeKaijuId;
  final List<String> terminalLogs;

  GameState({
    this.credits = 240,
    List<KaijuInstance> ownedKaijus = const [],
    this.activeKaijuId,
    List<String> terminalLogs = const ['Your room is ready.'],
  }) : ownedKaijus = List.unmodifiable(ownedKaijus),
       terminalLogs = List.unmodifiable(terminalLogs);

  KaijuInstance? get activeKaiju {
    if (ownedKaijus.isEmpty) return null;
    if (activeKaijuId == null) return ownedKaijus.first;
    return ownedKaijus.firstWhere(
      (k) => k.id == activeKaijuId,
      orElse: () => ownedKaijus.first,
    );
  }

  const GameState._(
    this.credits,
    this.ownedKaijus,
    this.activeKaijuId,
    this.terminalLogs,
  );

  GameState copyWith({
    int? credits,
    List<KaijuInstance>? ownedKaijus,
    KaijuId? activeKaijuId,
    List<String>? terminalLogs,
  }) {
    return GameState._(
      credits ?? this.credits,
      ownedKaijus == null ? this.ownedKaijus : List.unmodifiable(ownedKaijus),
      activeKaijuId ?? this.activeKaijuId,
      terminalLogs == null
          ? this.terminalLogs
          : List.unmodifiable(terminalLogs),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'credits': credits,
      'ownedKaijus': ownedKaijus.map((k) => k.toJson()).toList(),
      'activeKaijuId': activeKaijuId?.value,
      'terminalLogs': terminalLogs,
    };
  }

  factory GameState.fromJson(
    Map<String, Object?> json, {
    required DateTime now,
  }) {
    final rawKaijus = json['ownedKaijus'];
    final rawLogs = json['terminalLogs'];
    return GameState(
      credits: json.integer('credits') ?? GameState().credits,
      ownedKaijus:
          rawKaijus is List<Object?>
              ? rawKaijus
                  .whereType<Map<String, Object?>>()
                  .where(KaijuInstance.hasRequiredFields)
                  .map((entry) => KaijuInstance.fromJson(entry, now: now))
                  .toList(growable: false)
              : const [],
      activeKaijuId: switch (json.text('activeKaijuId')) {
        null => null,
        final value => KaijuId(value),
      },
      terminalLogs:
          rawLogs is List<Object?>
              ? rawLogs.whereType<String>().toList()
              : GameState().terminalLogs,
    );
  }
}
