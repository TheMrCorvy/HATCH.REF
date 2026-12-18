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
export '../models/game_state.dart';

class KaijuStateNotifier extends StateNotifier<GameState> {
  final OfflineStorageService _storage;
  final _resetTimers = <String, Timer>{};

  KaijuStateNotifier(
      {OfflineStorageService? storage, String? initialBootMessage})
      : this._(storage ?? OfflineStorageService(), initialBootMessage);

  KaijuStateNotifier._(this._storage, String? bootMessage)
      : super(restoreGame(_storage.readGame(), bootMessage, DateTime.now()));

  void _persist() {
    unawaited(_storage.writeGame(state));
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
      ownedKaijus: List.unmodifiable(updatedOwned),
      activeKaijuId: state.activeKaijuId ?? newKaiju.id,
      terminalLogs: state.logsWith(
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
      terminalLogs: state.logsWith(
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

    state = state.applyAction(kaiju, result, now);
    _persist();
    if (result.success) {
      _resetTimers.remove(kaiju.id)?.cancel();
      if (autoResetToIdle) {
        _resetTimers[kaiju.id] =
            Timer(result.duration, () => _finishAction(kaiju.id));
      }
    }
    return result;
  }

  void _finishAction(String id) {
    _resetTimers.remove(id);
    final specimen =
        state.ownedKaijus.where((entry) => entry.id == id).firstOrNull;
    if (specimen == null) return;
    state =
        state.replaceSpecimen(specimen.copyWith(currentActionState: 'idle'));
    _persist();
  }

  @override
  void dispose() {
    for (final timer in _resetTimers.values) {
      timer.cancel();
    }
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
