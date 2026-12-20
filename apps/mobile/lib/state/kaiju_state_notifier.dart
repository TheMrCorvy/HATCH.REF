import 'dart:async';
import '../models/game_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/naming/kaiju_name_generator.dart';
import '../models/kaiju_state.dart';
import '../plugins/executors/generic_user_action_executor.dart';
import '../plugins/models/action_plugin_config.dart';
import 'offline_storage_service.dart';
import 'settings_notifier.dart';
import 'game_transitions.dart';
import 'terminal_log.dart';
import 'sleep_recovery.dart';
import 'action_timers.dart';
import 'wall_clock.dart';
import '../plugins/plugin_registry.dart';
export '../models/game_state.dart';

class KaijuStateNotifier extends StateNotifier<GameState> {
  final OfflineStorageService _storage;
  final PluginRegistry _registry;
  final DateTime Function() _now;
  int _presentationDurationMs = 300;
  int get presentationDurationMs => _presentationDurationMs;
  late final _timers = ActionTimers(_registry.sleepConfig, _now, _onDue);

  KaijuStateNotifier({
    OfflineStorageService? storage,
    String? initialBootMessage,
    PluginRegistry? registry,
    DateTime Function() now = DateTime.now,
  }) : this._(
         storage ?? OfflineStorageService(),
         initialBootMessage,
         registry ?? PluginRegistry(),
         now,
       );

  KaijuStateNotifier._(
    this._storage,
    String? bootMessage,
    this._registry,
    this._now,
  ) : super(
        restoreGame(
          _storage.readGame(),
          bootMessage,
          _now(),
          sleep: _registry.sleepConfig,
        ),
      ) {
    for (final kaiju in state.ownedKaijus.where((k) => k.isSleeping)) {
      _timers.schedule(kaiju);
    }
  }

  void _persist() {
    unawaited(_storage.writeGame(state));
  }

  void resumeSleepRecovery() {
    final now = _now();
    var changed = false;
    final roster =
        state.ownedKaijus.map((kaiju) {
          if (!kaiju.isSleeping || kaiju.energy == 100) return kaiju;
          final rested = kaiju.recoverSleep(now, _timers.sleep);
          _timers.schedule(rested);
          if (rested != kaiju) changed = true;
          return rested;
        }).toList();
    if (!changed) return;
    state = state.copyWith(ownedKaijus: roster);
    _persist();
  }

  bool buyKaiju({
    required String kaijuType,
    required int price,
    String groupId = 'solo_local',
  }) {
    if (price < 0) return false;
    if (state.credits < price) {
      state = state.copyWith(
        terminalLogs: state.logsWith(
          'You need $price credits and have ${state.credits}.',
        ),
      );
      return false;
    }

    final nickname = generateKaijuName(kaijuType);
    final now = _now();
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
      ownedKaijus: List.unmodifiable(updatedOwned),
      activeKaijuId: state.activeKaijuId ?? newKaiju.id,
      terminalLogs: state.logsWith(
        'You acquired $nickname for $price credits.',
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
      terminalLogs: state.logsWith('${target.nickname} moved into the room.'),
    );
    _persist();
  }

  /// Updates a non-persistent presentation pose while a plugin scenario changes.
  void setActionPresentation(
    String action, {
    String? scenarioKey,
    int? durationMs,
  }) {
    if (durationMs != null) _presentationDurationMs = durationMs;
    final kaiju = state.activeKaiju;
    if (kaiju == null) return;
    final updated = kaiju.copyWith(
      currentActionState: action,
      actionRevision: kaiju.actionRevision + 1,
      activeScenarioId: scenarioKey,
    );
    // Cancel the previous action's reset or recovery tick before it can
    // replace a transition pose with idle.
    _timers.schedule(updated);
    state = state.replaceSpecimen(updated);
    _persist();
  }

  ActionResult? executePluginAction(
    ActionPluginConfig actionConfig, {
    bool autoResetToIdle = true,
  }) {
    final now = _now();
    final kaiju = state.activeKaiju?.recoverSleep(now, _timers.sleep);
    if (kaiju == null) return null;
    final result = GenericUserActionExecutor.execute(
      currentKaiju: kaiju,
      config: actionConfig,
      triggeredAt: now,
      availableActions: _registry.getEnabledUserActions(
        kaijuPhase: kaiju.agePhase,
      ),
    );

    state = state.applyAction(kaiju, result, now);
    _persist();
    if (result.success) {
      _timers.schedule(
        state.activeKaiju!,
        resetAfter: autoResetToIdle ? result.duration : null,
      );
    }
    return result;
  }

  void _onDue(String id) {
    final specimen =
        state.ownedKaijus.where((entry) => entry.id == id).firstOrNull;
    if (specimen == null) return;
    final updated =
        specimen.isSleeping
            ? specimen.recoverSleep(_now(), _timers.sleep)
            : specimen.copyWith(currentActionState: 'idle');
    if (updated != specimen) {
      state = state.replaceSpecimen(updated);
      _persist();
    }
    if (updated.isSleeping) _timers.schedule(updated);
  }

  @override
  void dispose() {
    _timers.dispose();
    super.dispose();
  }
}

final gameStateProvider = StateNotifierProvider<KaijuStateNotifier, GameState>((
  ref,
) {
  final storage = ref.watch(offlineStorageProvider);
  final bootMessage = ref.read(settingsProvider).bootMessage;
  return KaijuStateNotifier(
    storage: storage,
    initialBootMessage: bootMessage,
    registry: ref.watch(pluginRegistryProvider),
    now: ref.watch(wallClockProvider),
  );
});
