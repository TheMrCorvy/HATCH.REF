import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/kaiju_state.dart';
import 'kaiju_state_notifier.dart';

/// Convenience derived providers for credits, owned Kaijus, and active specimen.
final creditsProvider = Provider<int>((ref) {
  return ref.watch(gameStateProvider.select((s) => s.credits));
});

final ownedKaijusProvider = Provider<List<KaijuInstance>>((ref) {
  return ref.watch(gameStateProvider.select((s) => s.ownedKaijus));
});

final activeKaijuProvider = Provider<KaijuInstance?>((ref) {
  return ref.watch(gameStateProvider.select((s) => s.activeKaiju));
});
