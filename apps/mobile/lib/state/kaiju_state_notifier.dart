import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../engines/action_engine.dart';
import '../engines/scenario_engine.dart';
import '../models/game_state.dart';
import '../models/identifiers.dart';
import '../models/care_outcome.dart';
import '../models/purchase.dart';
import '../plugins/executors/generic_user_action_executor.dart';
import '../plugins/plugin_registry.dart';
import 'action_timers.dart';
import 'adoption.dart';
import 'game_transitions.dart';
import 'offline_storage_service.dart';
import 'settings_notifier.dart';
import 'stat_decay_calculator.dart';
import 'terminal_log.dart';
import 'wall_clock.dart';
export '../models/game_state.dart';

class KaijuStateNotifier extends StateNotifier<GameState> {
  final OfflineStorageService _storage;
  final PluginSnapshot _registry;
  final Adoption _adoption;
  final DateTime Function() _now;
  late final _travel = ScenarioEngine(_now);
  TravelProgress? travelFor(KaijuId id) => _travel.progressFor(id);
  late final _timers = ActionTimers(_registry.sleepConfig, _now, _onDue);
  Duration? transientDuration(KaijuId id) => _timers.transientDuration(id);

  void interruptTransient() {
    final id = state.activeKaiju?.id;
    if (id == null || transientDuration(id) == null) return;
    _timers.cancel(id);
    _onDue(id);
  }

  KaijuStateNotifier({
    required OfflineStorageService storage,
    required PluginSnapshot registry,
    required Adoption adoption,
    String? initialBootMessage,
    DateTime Function() now = DateTime.now,
  }) : _storage = storage,
       _registry = registry,
       _adoption = adoption,
       _now = now,
       super(_hydrate(storage, registry, initialBootMessage, now())) {
    for (final k in state.ownedKaijus.where((k) => k.isSleeping)) {
      _timers.schedule(k);
    }
  }
  static GameState _hydrate(
    OfflineStorageService storage,
    PluginSnapshot registry,
    String? greeting,
    DateTime now,
  ) => restoreGame(
    storage.readGame(now: now),
    greeting,
    now,
    sleep: registry.sleepConfig,
  );

  void _persist() => _storage.track(_storage.writeGame(state));

  void refreshStats() {
    final now = _now();
    final active = state.activeKaiju?.id;
    var next = state;
    var changed = false;
    final roster =
        state.ownedKaijus.map((kaiju) {
          final updated = computeElapsedOfflineState(
            kaiju: kaiju,
            currentTime: now,
            isActive: kaiju.id == active,
            sleep: _timers.sleep,
          );
          if (kaiju.isSleeping) {
            _timers.schedule(updated);
            if (!updated.isSleeping) {
              next = next.copyWith(
                terminalLogs: next.logsWith('${kaiju.nickname} woke up.'),
              );
            }
          }
          if (updated != kaiju) changed = true;
          return updated;
        }).toList();
    if (!changed) return;
    state = next.copyWith(ownedKaijus: roster);
    _persist();
  }

  PurchaseOutcome buyKaiju(CatalogItemId item) {
    final (:next, :outcome) = _adoption.buy(state, item, _now());
    state = next;
    if (outcome is Purchased) _persist();
    return outcome;
  }

  SwitchResult switchActiveKaiju(KaijuId id) {
    final target = state.ownedKaijus.where((k) => k.id == id).firstOrNull;
    if (target == null) return SwitchResult.notOwned;
    refreshStats();
    state = state.copyWith(
      activeKaijuId: id,
      terminalLogs: state.logsWith('${target.nickname} moved into the room.'),
    );
    _persist();
    return SwitchResult.selected;
  }

  Future<CareOutcome> executePluginAction(ActionKey key) async {
    refreshStats();
    final target = state.activeKaiju;
    if (target == null) return const NoCompanion();
    final id = target.id;
    final now = _now();
    final decision = resolveCare(target: target, key: key, snapshot: _registry);
    switch (decision) {
      case Blocked(:final cause, :final message):
        if (cause != CareBlock.traveling && cause != CareBlock.unavailable) {
          state = state.copyWith(terminalLogs: state.logsWith(message));
          _persist();
        }
        return Rejected(cause, message);
      case AcceptedCare():
        break;
    }
    if (decision case TravelTo(:final destination)) {
      final arrived = await _travel.transition(
        id: id,
        destination: destination,
        timing: decision.action.travel,
        wake: target.isSleeping ? _timers.sleep.wake : Duration.zero,
        entryAtWake: target.sleepCheckpoint?.difference(now),
        present: (pose, scene) => _present(id, pose, scene),
      );
      if (!arrived || !mounted) {
        return const Rejected(CareBlock.unavailable, 'Room closed.');
      }
    }
    final effect = GenericUserActionExecutor.execute(
      target: state.companion(id),
      action: decision.action,
    );
    final (:next, :outcome) = state.applyAction(
      target: id,
      effect: effect,
      now: decision is TravelTo ? _now() : now,
    );
    _timers.schedule(
      next.companion(id),
      resetAfter: switch (effect.presentation) {
        Transient(:final duration) => duration,
        Sleeping() => null,
      },
    );
    state = next;
    _persist();
    return outcome;
  }

  void _present(KaijuId id, TravelPose pose, ScenarioKey? scene) {
    final k = state.companion(id);
    final updated = k.copyWith(
      currentActionState: pose.wire,
      actionRevision: k.actionRevision + 1,
      activeScenarioId: scene,
    );
    _timers.schedule(updated);
    state = state.replaceSpecimen(updated);
    _persist();
  }

  void _onDue(KaijuId id) {
    final specimen =
        state.ownedKaijus.where((entry) => entry.id == id).firstOrNull;
    if (specimen == null) return;
    if (specimen.isSleeping) return refreshStats();
    state = state.replaceSpecimen(
      specimen.copyWith(currentActionState: 'idle'),
    );
    _persist();
  }

  @override
  void dispose() {
    _travel.dispose();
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
    adoption: ref.watch(adoptionProvider),
    now: ref.watch(wallClockProvider),
  );
});
