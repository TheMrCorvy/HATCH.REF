import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/naming/kaiju_name_generator.dart';
import '../core/sprite_engine/kaiju_definition.dart';
import '../models/game_state.dart';
import '../models/identifiers.dart';
import '../models/kaiju_state.dart';
import '../models/purchase.dart';
import 'terminal_log.dart';

final catalogProvider = Provider<List<KaijuDefinition>>(
  (_) => List.unmodifiable(kaijuCatalog),
);
final adoptionProvider = Provider<Adoption>(
  (ref) => Adoption({
    for (final entry in ref.watch(catalogProvider))
      CatalogItemId(entry.itemId): (
        type: KaijuTypeKey(entry.kaijuType),
        price: CreditPrice(entry.priceCredits),
      ),
  }),
);

KaijuId _newId(DateTime now, int index) =>
    KaijuId('kaiju_${now.microsecondsSinceEpoch}_$index');

class Adoption {
  final Catalog catalog;
  final String Function(String) nameFor;
  final KaijuId Function(DateTime, int) idFor;
  Adoption(
    Catalog offers, {
    this.nameFor = generateKaijuName,
    this.idFor = _newId,
  }) : catalog = Map.unmodifiable(offers);

  ({GameState next, PurchaseOutcome outcome}) buy(
    GameState game,
    CatalogItemId item,
    DateTime now,
  ) {
    final offer = catalog[item];
    if (offer == null) return (next: game, outcome: const UnknownItem());
    final cost = offer.price.value;
    if (game.credits < cost) {
      return (
        next: game.copyWith(
          terminalLogs: game.logsWith(
            'You need $cost credits and have ${game.credits}.',
          ),
        ),
        outcome: InsufficientFunds(offer.price, game.credits),
      );
    }
    final id = idFor(now, game.ownedKaijus.length + 1);
    if (game.ownedKaijus.any((k) => k.id == id)) {
      throw StateError('Duplicate generated companion ID');
    }
    final nickname = nameFor(offer.type.value);
    final companion = KaijuInstance(
      id: id,
      kaijuType: offer.type,
      nickname: nickname,
      lastInteractionTimestamp: now,
    );
    final next = game.copyWith(
      credits: game.credits - cost,
      ownedKaijus: [...game.ownedKaijus, companion],
      activeKaijuId: game.activeKaiju?.id ?? id,
      terminalLogs: game.logsWith('You acquired $nickname for $cost credits.'),
    );
    return (next: next, outcome: Purchased(id, offer.price));
  }
}
