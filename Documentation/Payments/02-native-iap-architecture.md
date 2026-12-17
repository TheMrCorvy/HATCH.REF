# Payments: 02 Native In-App Purchase Architecture (Flutter)

This document details the native technical implementation of **Google Play Billing** and **Apple StoreKit 2** using the official Flutter **`in_app_purchase`** package.

---

Phase 4 introduces consumable credit packs. The example assumes a 240-credit balance before purchase. Use storefront prices and the authenticated account on the server.

## 1. Native IAP Lifecycle Architecture

```mermaid
sequenceDiagram
    autonumber
    actor Player as Mobile Player
    participant App as Flutter App (in_app_purchase)
    participant Storefront as Google Play / App Store
    participant Backend as Supabase Edge Function
    participant StoreAPI as Google / Apple Server API
    participant DB as PostgreSQL Database

    Player->>App: Tap [ Buy 500 Credits (localized price) ]
    App->>Storefront: buyConsumable(ProductDetails: credits_500)
    Storefront->>Player: Display Native Biometric Checkout
    Player->>Storefront: Confirms Payment
    Storefront-->>App: PurchaseStatus.purchased (PurchaseDetails)

    Note over App,Backend: Crucial: Server-Side Receipt Verification
    App->>Backend: POST /v1/iap/verify { platform, sku, purchaseToken } + bearer session
    Backend->>StoreAPI: Validate Receipt with Google Play / Apple Server
    StoreAPI-->>Backend: Verified Valid & Not Revoked

    Backend->>DB: SELECT add_credits(userId, 500, 'IAP_PURCHASE', orderId)
    Note over Backend,DB: add_credits() handles idempotency, ledger insert,<br/>and balance update atomically. Never call UPDATE credits directly.

    Backend-->>App: { success: true, creditsAdded: 500, newBalance: 740 }
    App->>Storefront: completePurchase(purchaseDetails)
    App-->>Player: [ CREDITS UPDATED: +500 CR ]
```

---

## 2. Client and server responsibilities

1. Subscribe to `InAppPurchase.purchaseStream` and retrieve localized product data. Start native checkout for the selected consumable. Pending and cancelled purchases grant nothing.
2. Submit the [verification request](../Contracts/01-openapi-spec.yaml) with `android` or `ios`, the SKU and the platform verification data. Derive the player from the session. Never accept a client-supplied price, reward amount or beneficiary.
3. The server verifies the purchase with the store, checks the product, account binding and purchase state, and determines the credit amount. Store notifications and client verification use the same verified purchase identity.
4. In a single database transaction, record the purchase and apply [the ledger operation](../Security/03-attack-prevention.md). For an already fulfilled purchase by the same account, report success without a second credit. Reject ownership conflicts.
5. After confirmation, reconcile the displayed balance and complete the pending store transaction. Retry transient verification failures against the same identity.

Refund and revocation handling requires a policy for previously spent credits before enabling production sales.
