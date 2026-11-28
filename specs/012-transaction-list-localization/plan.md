# Implementation Plan: Transaction List Localization and Compact Rows

**Branch**: `012-transaction-list-localization` | **Date**: 2026-11-14 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/012-transaction-list-localization/spec.md`

## Summary

Show each transaction's localized category label beside its existing formatted amount on one visible line in the Transactions tab. Reuse the existing stable-ID category translation map, currency formatter, category icon badge, and income/expense amount colors. Keep the shared row's current Dashboard presentation by selecting compact behavior only for ledger rows. No transaction data, currency rules, storage, dependencies, or public interfaces change.

## Technical Context

**Language/Version**: Dart `^3.13.7`; Flutter version follows the repository's Flutter SDK dependency.

**Primary Dependencies**: Existing Flutter Material widgets, `flutter_bloc`, `flutter_localizations`, `intl`, and generated `AppLocalizations`; no new dependency is needed.

**Storage**: None added or changed. Category translations are resolved at presentation time; transaction records and `amountMinorUnits` remain unchanged.

**Testing**: No automated tests, per project constitution. Validate with the configured formatter, Flutter static analysis, code review, and manual runtime review.

**Target Platform**: Existing Flutter application targets (Android, iOS, web, Windows, macOS, and Linux where enabled by the repository/toolchain).

**Project Type**: Single Flutter application.

**Performance Goals**: Visible ledger category labels reflect the active locale within one second, consistent with the feature specification.

**Constraints**: Compact layout is restricted to the Transactions tab. Show only the category label and amount on the row; retain the category icon badge and income/expense amount styling. Truncate category text with an ellipsis before the amount becomes unreadable. Preserve Dashboard recent-row content, currency presentation, calculations, and all transaction values. Add no automated tests or new dependencies.

**Scale/Scope**: 24 predefined category IDs, two existing locales (English and Vietnamese), and the Transactions-tab transaction rows. No new data entities or external interfaces.

## Constitution Check

- **Clean Code**: Pass. Reuse existing localization and formatting helpers; keep the ledger presentation choice explicit and avoid duplicating translation or currency rules.
- **Simple UX**: Pass. Display the two requested values together in a compact row and remove secondary row copy only in the specified tab.
- **Responsive Design**: Pass with validation requirement. Give the amount stable readable space and allow the category label to truncate at narrow widths and increased text scale.
- **Minimal Dependencies**: Pass. Existing dependencies provide the required localization and UI capabilities; no package is added.
- **No Automated Testing**: Pass. Use formatter, analyzer, manual review, and runtime verification; do not add or run automated tests.
- **Technology Constraints**: Pass. Remain within the repository's declared Flutter and Dart toolchain.

No constitution violations or exceptions are required.

## Project Structure

### Documentation (this feature)

```text
specs/012-transaction-list-localization/
|-- plan.md
|-- research.md
|-- data-model.md
|-- quickstart.md
|-- spec.md
|-- checklists/requirements.md
`-- tasks.md                 # Created by the later speckit-tasks phase
```

### Source Code (repository root)

```text
lib/
|-- l10n/
|   |-- category_localizations.dart  # Existing stable-ID translations and fallback
|   `-- generated/                   # Existing generated English/Vietnamese strings
|-- models/
|   `-- category.dart                # Existing category identity and English label
|-- screens/
|   |-- transactions/widgets/
|   |   `-- ledger_transaction_row.dart # Select compact ledger presentation
|   `-- dashboard/widgets/
|       `-- recent_transaction_row.dart # Preserve current Dashboard presentation
`-- shared/
    |-- formatters/
    |   `-- currency_formatter.dart  # Existing locale-aware amount presentation
    `-- widgets/
        `-- transaction_list_item.dart # Shared row with ledger-only compact mode
```

**Structure Decision**: Keep the single Flutter app and its current shared row component. Add a presentation mode or equivalent ledger-specific path so `LedgerTransactionRow` receives a localized category-and-amount row while `RecentTransactionRow` keeps its existing description/date layout. Use the current generated localization accessors and category-ID mapper; do not introduce persistent localization data or a new external interface.

## Phase 0: Research Summary

Decisions, rationale, and alternatives are documented in [research.md](research.md). The repository already maps all stable category IDs to localized labels with an English label fallback. The shared row is used by both the ledger and Dashboard, so compact behavior must be scoped to ledger use. Reuse the existing currency formatter, icon badge, and amount colors.

## Phase 1: Design Summary

- [data-model.md](data-model.md) describes the existing Category and Transaction fields and the derived row presentation; no persistent model changes are required.
- No public API, external integration, or inter-system contract exists; no `contracts/` artifact is needed.
- [quickstart.md](quickstart.md) documents formatting, static analysis, and manual locale/layout review. It contains no automated test steps, consistent with the constitution.

## Constitution Check (Post-Design)

- Ledger-only compact behavior preserves the Dashboard's existing row content: **Pass**.
- Category labels are resolved from stable IDs at render time and fall back to the existing readable label: **Pass**.
- Amounts remain right-aligned and use existing locale formatting and type colors: **Pass**.
- Narrow-width and increased-text-scale review is included in the manual validation guide: **Pass**.
- No dependencies, persistence changes, public interfaces, or automated tests are introduced: **Pass**.

No unresolved technical clarifications remain.

## Complexity Tracking

No constitution violations; no complexity exception is required.