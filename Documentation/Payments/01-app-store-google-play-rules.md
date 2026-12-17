# Phase 4 storefront rules and product scope

The game sells consumable credit packs through Google Play Billing on Android and StoreKit on iOS. Use native checkout for these packs in both apps. Store eligibility and exceptions depend on market and program. Verify the current [Google Play payments policy](https://support.google.com/googleplay/android-developer/answer/9858738) and [Apple review guidelines, section 3.1](https://developer.apple.com/app-store/review/guidelines/) for each release.

## Product catalog

- `credits_240` and `credits_500` are example repeatable packs. Final prices and availability come from the storefront. Show the localized price from the SDK.
- Adopt Kaijus and purchase furniture or cosmetics with personal game credits. These operations use the game store and the server ledger.
- Exclusive unlocks and subscriptions are future ideas. They need separate entitlement, restoration and refund rules before launch.

## Release checks

1. Verify platform fees and reduced-rate eligibility for the enrolled developer account before estimating net proceeds.
2. Link the privacy policy and terms of use in settings and the listing.
3. Test pending, cancelled, verified, duplicate and revoked purchases. A returning player recovers the server balance by signing in. A restore operation must never issue the same consumable credits again.
4. Follow [Payments/02](02-native-iap-architecture.md) for fulfillment and [Payments/03](03-argentina-payout-guide.md) for developer settlement.
