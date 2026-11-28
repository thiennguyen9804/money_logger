# Research: Transaction List Localization and Compact Rows

## Decision 1: Resolve category labels from stable category IDs

**Decision**: Reuse the existing category localization mapping and generated English/Vietnamese strings. Resolve the label at render time from the active app localization. If an ID has no mapping, use the category's existing readable label as fallback.

**Rationale**: Stable IDs are not dependent on English display text, and resolving labels during build follows locale changes immediately. The existing map already covers all 24 predefined categories and has a fallback path.

**Alternatives considered**:
- Translate category names by matching their current English labels: rejected because display text is mutable and is a weaker identity key.
- Persist translated category names on transactions: rejected because it duplicates presentation data and could become stale when the app language changes.

**Repository references**: `lib/l10n/category_localizations.dart`, `lib/l10n/generated/app_localizations.dart`, `lib/models/category.dart`, and the category definitions under `lib/models/`.

## Decision 2: Scope compact layout to ledger rows

**Decision**: Add an explicit compact presentation choice to the shared transaction row, or an equivalent ledger-only presentation path. Enable it through `LedgerTransactionRow`; leave `RecentTransactionRow` on the existing description/date presentation.

**Rationale**: `TransactionListItem` is shared by the Transactions tab and Dashboard. A global layout change would contradict the clarification that Dashboard recent rows retain their current presentation. In compact mode, the localized category label becomes the sole left-side text and the existing amount remains on the right.

**Alternatives considered**:
- Redesign the shared row globally: rejected because it changes Dashboard behavior outside the agreed scope.
- Duplicate the full row widget for the ledger: avoid unless the existing widget cannot express the two presentation modes cleanly; it would duplicate icon, amount, and accessibility behavior.

**Responsive behavior**: Let the category label yield width first and truncate with an ellipsis; reserve enough width for the amount to remain readable at narrow widths and increased text scale.

**Repository references**: `lib/shared/widgets/transaction_list_item.dart`, `lib/screens/transactions/widgets/ledger_transaction_row.dart`, `lib/screens/dashboard/widgets/recent_transaction_row.dart`, and `lib/screens/dashboard/dashboard_screen.dart`.

## Decision 3: Preserve current amount and icon presentation

**Decision**: Continue to use the existing category icon badge, locale-aware currency formatter, and income/expense amount colors. Do not modify amount values, calculation rules, or locale behavior.

**Rationale**: These behaviors are already established and explicitly out of scope for this feature; reuse keeps the row visually and numerically consistent with other screens.

**Alternatives considered**:
- Add row-specific currency formatting or recalculate amounts for this layout: rejected because it duplicates existing behavior and violates the scope constraint.

**Repository references**: `lib/shared/formatters/currency_formatter.dart`, `lib/shared/widgets/category_icon.dart`, and `lib/shared/widgets/transaction_list_item.dart`.

## Decision 4: No new persistence or external contract

**Decision**: Keep category translation as derived UI presentation. Add no database fields, preference keys, packages, APIs, or `contracts/` artifact.

**Rationale**: The feature only changes how existing transaction data is presented; there is no new state to persist or system boundary to document.

**Alternatives considered**: Adding a persisted localized label or an external category service was unnecessary for the stated feature and would increase maintenance scope.