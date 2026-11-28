# Data Model: Transaction List Localization and Compact Rows

This feature does not add or persist data. It presents existing Category and Transaction values in a locale-aware row.

## Existing entities

### Category

| Field | Meaning | Feature behavior |
|---|---|---|
| `id` | Stable identity for a predefined category | Selects the localized display label. |
| `label` | Existing English display label | Provides a readable fallback when the active localization has no entry. |
| `icon` / optional icon asset | Existing visual representation | Continues to render in the category icon badge. |
| `type` | Income or expense classification | Remains associated with the transaction for amount styling. |

There are 24 predefined categories. Category IDs and stored category values do not change.

### Transaction

| Field | Meaning | Feature behavior |
|---|---|---|
| `id` | Stable transaction identity | Unchanged. |
| `category` | Category assigned to the transaction | Supplies the stable category ID and display fallback. |
| `amountMinorUnits` | Existing numeric transaction amount | Formatted by the current formatter; never changed by this feature. |
| `type` | Income or expense classification | Preserves the existing amount color treatment. |
| `description` | Transaction description | Not shown as a secondary line in compact Transactions-tab rows; remains available to other screens. |
| `createdAt`, `sequence` | Existing ordering and date data | Unchanged; not required for the compact row label. |

## Derived transaction-row presentation

For compact ledger presentation, derive these values when rendering:

- **Category label**: active-locale translation selected by `Category.id`, falling back to `Category.label`.
- **Amount text**: existing locale-formatted amount derived from `amountMinorUnits`.
- **Amount tone**: existing income, expense, or neutral color derived from amount and transaction type.
- **Icon**: existing category icon badge presentation.

The compact row displays the category label and amount on one line. The category label may ellipsize; the amount remains right-aligned and readable. No derived value is written back to Category or Transaction.

## Relationships and invariants

- A Transaction refers to one Category.
- The category translation lookup is based on the stable category ID, not the translated label.
- Compact presentation applies only to Transactions-tab rows. Dashboard recent rows retain their current description/date layout.
- Currency formatting and transaction calculations remain unchanged.