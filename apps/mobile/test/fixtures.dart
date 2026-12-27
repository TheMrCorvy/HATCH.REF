import 'package:tamagotchi_mobile/models/identifiers.dart';
import 'package:tamagotchi_mobile/models/purchase.dart';
import 'package:tamagotchi_mobile/state/adoption.dart';

const eat = ActionKey('eat'),
    sleep = ActionKey('sleep'),
    play = ActionKey('play');
const firstItem = CatalogItemId('item_pipscale'),
    secondItem = CatalogItemId('item_boltbud');

Adoption fixedAdoption() => Adoption(
  {
    firstItem: (price: CreditPrice(120), type: const KaijuTypeKey('pipscale')),
    secondItem: (price: CreditPrice(120), type: const KaijuTypeKey('boltbud')),
  },
  nameFor: (_) => 'Kai',
  idFor: (_, i) => KaijuId('specimen_$i'),
);
