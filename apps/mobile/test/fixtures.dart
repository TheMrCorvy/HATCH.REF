import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/purchase.dart';
import 'package:tamagotchi_mobile/state/adoption.dart';

const eat = ActionKey('eat'),
    sleep = ActionKey('sleep'),
    play = ActionKey('play');
const firstItem = CatalogItemId('item_godzilla'),
    secondItem = CatalogItemId('item_cyber_godzilla');

Adoption fixedAdoption() => Adoption(
  {
    firstItem: (price: CreditPrice(120), type: const KaijuTypeKey('godzilla')),
    secondItem: (
      price: CreditPrice(120),
      type: const KaijuTypeKey('cyber_godzilla'),
    ),
  },
  nameFor: (_) => 'Kai',
  idFor: (_, i) => KaijuId('specimen_$i'),
);
