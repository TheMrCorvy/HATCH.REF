import 'identifiers.dart';

extension type CreditPrice._(int value) {
  factory CreditPrice(int amount) {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount', 'Negative price');
    }
    return CreditPrice._(amount);
  }
}

typedef PurchaseOffer = ({KaijuTypeKey type, CreditPrice price});
typedef Catalog = Map<CatalogItemId, PurchaseOffer>;

sealed class PurchaseOutcome {
  const PurchaseOutcome();
}

final class Purchased extends PurchaseOutcome {
  final KaijuId id;
  final CreditPrice paid;
  const Purchased(this.id, this.paid);
}

final class InsufficientFunds extends PurchaseOutcome {
  final CreditPrice requiredPrice;
  final int availableCredits;
  const InsufficientFunds(this.requiredPrice, this.availableCredits);
}

final class UnknownItem extends PurchaseOutcome {
  const UnknownItem();
}
