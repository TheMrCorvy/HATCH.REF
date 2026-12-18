import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'saved_fields.dart';
import 'kaiju_state.dart';

@immutable
class GameState {
  final int credits;
  final List<KaijuInstance> _ownedKaijus;
  List<KaijuInstance> get ownedKaijus => UnmodifiableListView(_ownedKaijus);
  final String? activeKaijuId;
  final List<String> _terminalLogs;
  List<String> get terminalLogs => UnmodifiableListView(_terminalLogs);

  const GameState({
    this.credits = 240,
    List<KaijuInstance> ownedKaijus = const [],
    this.activeKaijuId,
    List<String> terminalLogs = const [
      '> INITIALIZING VIRTUAL HABITAT...',
      '> SYSTEM BOOT SUCCESSFUL.',
    ],
  })  : _ownedKaijus = ownedKaijus,
        _terminalLogs = terminalLogs;

  KaijuInstance? get activeKaiju {
    if (ownedKaijus.isEmpty) return null;
    if (activeKaijuId == null) return ownedKaijus.first;
    return ownedKaijus.firstWhere(
      (k) => k.id == activeKaijuId,
      orElse: () => ownedKaijus.first,
    );
  }

  GameState copyWith({
    int? credits,
    List<KaijuInstance>? ownedKaijus,
    String? activeKaijuId,
    List<String>? terminalLogs,
  }) {
    return GameState(
      credits: credits ?? this.credits,
      ownedKaijus:
          ownedKaijus == null ? _ownedKaijus : List.unmodifiable(ownedKaijus),
      activeKaijuId: activeKaijuId ?? this.activeKaijuId,
      terminalLogs: terminalLogs == null
          ? _terminalLogs
          : List.unmodifiable(terminalLogs),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'credits': credits,
      'ownedKaijus': ownedKaijus.map((k) => k.toJson()).toList(),
      'activeKaijuId': activeKaijuId,
      'terminalLogs': terminalLogs,
    };
  }

  factory GameState.fromJson(Map<String, Object?> json) {
    final rawKaijus = json['ownedKaijus'];
    final rawLogs = json['terminalLogs'];
    return GameState(
      credits: json.integer('credits') ?? const GameState().credits,
      ownedKaijus: rawKaijus is List<Object?>
          ? rawKaijus
              .whereType<Map<String, Object?>>()
              .where(KaijuInstance.hasRequiredFields)
              .map(KaijuInstance.fromJson)
              .toList(growable: false)
          : const [],
      activeKaijuId: json.text('activeKaijuId'),
      terminalLogs: rawLogs is List<Object?>
          ? rawLogs.whereType<String>().toList()
          : const GameState().terminalLogs,
    );
  }
}
