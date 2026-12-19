import '../models/game_state.dart';

extension TerminalLog on GameState {
  List<String> logsWith(String message) {
    final updated = [...terminalLogs, message];
    if (updated.length > 25) {
      return List.unmodifiable(updated.skip(updated.length - 25));
    }
    return List.unmodifiable(updated);
  }
}
