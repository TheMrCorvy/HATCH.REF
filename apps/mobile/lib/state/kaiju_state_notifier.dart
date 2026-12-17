import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/naming/kaiju_name_generator.dart';
import '../models/kaiju_state.dart';
import '../plugins/executors/generic_user_action_executor.dart';
import '../plugins/models/action_plugin_config.dart';
import 'offline_storage_service.dart';
import 'settings_notifier.dart';
import 'stat_decay_calculator.dart';

@immutable
class GameState {
  final int credits;
  final List<KaijuInstance> ownedKaijus;
  final String? activeKaijuId;
  final List<String> terminalLogs;

  const GameState({
    this.credits = 240,
    this.ownedKaijus = const [],
    this.activeKaijuId,
    this.terminalLogs = const [
      '> INITIALIZING VIRTUAL HABITAT...',
      '> SYSTEM BOOT SUCCESSFUL.',
    ],
  });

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
      ownedKaijus: ownedKaijus ?? this.ownedKaijus,
      activeKaijuId: activeKaijuId ?? this.activeKaijuId,
      terminalLogs: terminalLogs ?? this.terminalLogs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'credits': credits,
      'ownedKaijus': ownedKaijus.map((k) => k.toJson()).toList(),
      'activeKaijuId': activeKaijuId,
      'terminalLogs': terminalLogs,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    final rawKaijus = json['ownedKaijus'] as List?;
    final rawLogs = json['terminalLogs'] as List?;
    return GameState(
      credits: (json['credits'] as num?)?.toInt() ?? 240,
      ownedKaijus: rawKaijus != null
          ? rawKaijus
              .whereType<Map>()
              .map((m) => KaijuInstance.fromJson(Map<String, dynamic>.from(m)))
              .toList()
          : const [],
      activeKaijuId: json['activeKaijuId'] as String?,
      terminalLogs: rawLogs != null
          ? rawLogs.map((e) => e.toString()).toList()
          : const [
              '> INITIALIZING VIRTUAL HABITAT...',
              '> SYSTEM BOOT SUCCESSFUL.',
            ],
    );
  }
}

class KaijuStateNotifier extends StateNotifier<GameState> {
  final OfflineStorageService _storage;
  Timer? _actionResetTimer;

  KaijuStateNotifier({
    OfflineStorageService? storage,
    String? initialBootMessage,
  })  : _storage = storage ?? OfflineStorageService(),
        super(_hydrateAndDecay(
            storage ?? OfflineStorageService(), initialBootMessage));

  static GameState _hydrateAndDecay(
    OfflineStorageService storage,
    String? bootMessage,
  ) {
    final bootLine = bootMessage != null && bootMessage.isNotEmpty
        ? '> $bootMessage'
        : '> INITIALIZING VIRTUAL HABITAT... TITAN SPECIMEN OBSERVED.';

    final savedMap = storage.readJsonMap(OfflineStorageService.gameStateKey);
    if (savedMap == null) {
      return GameState(
        credits: 240,
        ownedKaijus: const [],
        activeKaijuId: null,
        terminalLogs: [
          bootLine,
          '> NO ACTIVE SPECIMEN IN HABITAT. ACCESS [02:SHOP] TO ACQUIRE.',
        ],
      );
    }

    final loaded = GameState.fromJson(savedMap);
    final now = DateTime.now();
    final decayedKaijus = loaded.ownedKaijus.map((k) {
      final isActive =
          k.id == (loaded.activeKaijuId ?? loaded.ownedKaijus.first.id);
      return computeElapsedOfflineState(
        kaiju: k.copyWith(currentActionState: 'idle'),
        currentTime: now,
        isActive: isActive,
      );
    }).toList();

    return loaded.copyWith(
      ownedKaijus: decayedKaijus,
      terminalLogs: [
        bootLine,
        if (decayedKaijus.isNotEmpty)
          '> ${decayedKaijus.firstWhere((k) => k.id == loaded.activeKaijuId, orElse: () => decayedKaijus.first).moodLogMessage}',
      ],
    );
  }

  void _persist() {
    _storage.writeJsonMap(
      OfflineStorageService.gameStateKey,
      state.toJson(),
    );
  }

  List<String> _appendLog(String message) {
    final formatted = message.startsWith('>') ? message : '> $message';
    final updated = [...state.terminalLogs, formatted];
    if (updated.length > 25) {
      return updated.sublist(updated.length - 25);
    }
    return updated;
  }

  /// Acquires a new Kaiju specimen from the store.
  /// Strictly auto-generates a JoJo-inspired designation per `NameGeneration/01`.
  bool buyKaiju({
    required String kaijuType,
    required int price,
    String groupId = 'solo_local',
  }) {
    if (state.credits < price) {
      state = state.copyWith(
        terminalLogs: _appendLog(
          '> [ALERT] Insufficient credits! Need $price CR, available: ${state.credits} CR.',
        ),
      );
      return false;
    }

    final nickname = generateKaijuName(kaijuType);
    final now = DateTime.now();
    final newKaiju = KaijuInstance(
      id: 'kaiju_${now.microsecondsSinceEpoch}_${state.ownedKaijus.length + 1}',
      groupId: groupId,
      kaijuType: kaijuType,
      nickname: nickname,
      lastInteractionTimestamp: now,
    );

    final updatedOwned = [...state.ownedKaijus, newKaiju];
    state = state.copyWith(
      credits: state.credits - price,
      ownedKaijus: updatedOwned,
      activeKaijuId: state.activeKaijuId ?? newKaiju.id,
      terminalLogs: _appendLog(
        '> ACQUIRED SPECIMEN [$nickname] (${kaijuType.toUpperCase()}) FOR $price CR!',
      ),
    );
    _persist();
    return true;
  }

  void switchActiveKaiju(String kaijuId) {
    final target = state.ownedKaijus.where((k) => k.id == kaijuId).firstOrNull;
    if (target == null) return;

    state = state.copyWith(
      activeKaijuId: kaijuId,
      terminalLogs: _appendLog(
        '> DEPLOYED SPECIMEN [${target.nickname}] TO HABITAT ROOM.',
      ),
    );
    _persist();
  }

  ActionResult? executePluginAction(
    ActionPluginConfig actionConfig, {
    bool autoResetToIdle = true,
  }) {
    final kaiju = state.activeKaiju;
    if (kaiju == null) return null;

    final now = DateTime.now();
    final result = GenericUserActionExecutor.execute(
      currentKaiju: kaiju,
      config: actionConfig,
      triggeredAt: now,
    );

    if (!result.success) {
      state = state.copyWith(
        terminalLogs: _appendLog(result.message),
      );
      _persist();
      return result;
    }

    final updatedKaiju = kaiju.copyWith(
      hunger: (kaiju.hunger + result.hungerDelta).clamp(0, 100),
      energy: (kaiju.energy + result.energyDelta).clamp(0, 100),
      happiness: (kaiju.happiness + result.happinessDelta).clamp(0, 100),
      currentActionState: result.animationSequence,
      activeScenarioId: result.targetScenarioId,
      lastInteractionTimestamp: now,
    );

    state = state.copyWith(
      credits: state.credits + result.creditsEarned,
      ownedKaijus: state.ownedKaijus
          .map((k) => k.id == kaiju.id ? updatedKaiju : k)
          .toList(),
      terminalLogs: _appendLog(result.message),
    );
    _persist();

    if (autoResetToIdle && result.duration > Duration.zero) {
      _actionResetTimer?.cancel();
      _actionResetTimer = Timer(result.duration, () {
        if (!mounted) return;
        final current = state.activeKaiju;
        if (current != null && current.id == updatedKaiju.id) {
          final resetKaiju = current.copyWith(currentActionState: 'idle');
          state = state.copyWith(
            ownedKaijus: state.ownedKaijus
                .map((k) => k.id == current.id ? resetKaiju : k)
                .toList(),
          );
          _persist();
        }
      });
    }

    return result;
  }

  @override
  void dispose() {
    _actionResetTimer?.cancel();
    super.dispose();
  }
}

final gameStateProvider =
    StateNotifierProvider<KaijuStateNotifier, GameState>((ref) {
  final storage = ref.watch(offlineStorageProvider);
  final bootMessage = ref.read(settingsProvider).bootMessage;
  return KaijuStateNotifier(
    storage: storage,
    initialBootMessage: bootMessage,
  );
});
