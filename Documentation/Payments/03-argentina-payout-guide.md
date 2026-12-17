# Argentina developer payout planning

Phase 4 separates player purchases from developer settlement. A verified purchase updates the player’s credits independently of when a storefront remits proceeds. The intended payout route is an Argentine USD account via SWIFT, subject to support by each storefront, the bank and the applicable rules.

## Before enabling payments

1. Confirm the legal payee, contracting entity, account type, supported settlement currencies and payout schedule in each developer console. Complete the agreements and tax forms for that payee. Do not assume that an individual and a company file the same forms.
2. Obtain incoming transfer instructions from the receiving bank’s COMEX department. Verify the beneficiary, account identifier, SWIFT/BIC, intermediary bank, fees and required supporting documents directly with the bank.
3. Confirm the payment classification, applicable deadlines, currency conversion rules and any limits against the [BCRA’s current regulations](https://www.bcra.gob.ar/) and the bank’s instructions. Record the date and applicable rule when preparing the release. Do not hardcode an annual allowance, exchange rate, concept code or settlement time into the game.
4. Confirm the invoice recipient and taxable amount with an Argentine accountant using the signed agreement and settlement statement. For a qualifying service export under monotributo, consult [ARCA’s invoicing guidance](https://www.arca.gob.ar/monotributo/exportacion-servicios/) on the export point of sale and Factura E. Confirm separately how royalties or other classifications apply.

## For each settlement

Reconcile gross sales, refunds, storefront commission, withholding, net proceeds, bank charges and the actual deposit. Keep the statement, invoice where applicable, bank submission and transfer confirmation together. Resolve discrepancies through the platform and bank. Never alter a player’s credit balance to account for a developer payout discrepancy.
