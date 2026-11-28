---

description: "Task list for transaction list localization and compact rows"
---

# Tasks: Transaction List Localization and Compact Rows

**Input**: Design documents from `/specs/012-transaction-list-localization/`

**Prerequisites**: `spec.md`, `plan.md`, `research.md`, and `data-model.md` are complete. No external contracts apply.

**Tests**: No automated tests are included, in accordance with the project constitution. Static analysis, formatting, manual code review, and manual runtime review are used for validation.

**Organization**: Tasks are grouped by user story. User Story 2 follows User Story 1 because the compact row uses the localized category label established by US1.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel without touching the same files or depending on unfinished work.
- **[Story]**: User-story label for story-specific tasks.
- Every task includes the repository paths it changes or validates.

## Path Conventions

- Single Flutter application; application code is under `lib/`.
- Feature design and manual validation guidance are under `specs/012-transaction-list-localization/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and shared dependencies.

No setup tasks are required. Flutter localization, generated English/Vietnamese resources, the category-ID label map, and currency formatting are already present. This feature adds no dependencies or persisted data.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared infrastructure required before story implementation.

No foundational code changes are required. The existing localized category resolver and transaction row infrastructure are the prerequisites for the user stories.

---

## Phase 3: User Story 1 - Read transaction categories in the selected language (Priority: P1) - MVP

**Goal**: Show the active-locale category label for each transaction in the Transactions tab, including the existing readable fallback for unmapped category IDs.

**Independent Test**: Open Transactions in English and Vietnamese and review predefined category rows; confirm labels change immediately and Dashboard recent rows keep their current presentation.

### Implementation for User Story 1

- [X] T001 [US1] Resolve each Transactions-tab row's category label from the active `AppLocalizations` using `localizedCategoryLabel` in `lib/screens/transactions/widgets/ledger_transaction_row.dart` and `lib/l10n/category_localizations.dart`; preserve the existing fallback to `Category.label` for unmapped IDs.

**Checkpoint**: All 24 predefined categories display in the selected language in the Transactions tab; no transaction data or Dashboard row content changes.

---

## Phase 4: User Story 2 - Scan each transaction row at a glance (Priority: P2)

**Goal**: Show the localized category label and amount on one visible line in the Transactions tab, retaining the icon badge, amount alignment, and income/expense colors.

**Independent Test**: Review income, expense, and neutral rows at a narrow width and increased text scale. Confirm each ledger row has one text line, the category truncates with an ellipsis when needed, and the amount remains readable and right-aligned.

### Implementation for User Story 2

- [X] T002 [US2] Add a compact presentation mode to `TransactionListItem` in `lib/shared/widgets/transaction_list_item.dart` that renders only the provided localized category label and amount on one line, hides description/secondary/type text in compact mode, preserves the existing default layout, and keeps the amount accessible and right-aligned while the category label ellipsizes.
- [X] T003 [US2] Enable compact presentation for ledger rows in `lib/screens/transactions/widgets/ledger_transaction_row.dart`; leave `lib/screens/dashboard/widgets/recent_transaction_row.dart` on the default presentation so Dashboard rows retain their current description/date content.

**Checkpoint**: Transactions-tab rows meet the single-line requirement; Dashboard rows remain unchanged.

---

## Phase 5: Polish & Cross-Cutting Validation

**Purpose**: Validate localization, responsive layout, and preservation of existing behavior without automated tests.

- [X] T004 Run `dart format --output=none --set-exit-if-changed lib` and `flutter analyze` for the application sources under `lib/`.
- [ ] T005 Follow the manual locale, category, narrow-width, text-scale, amount, fallback, and Dashboard regression review in `specs/012-transaction-list-localization/quickstart.md`.

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No work; existing dependencies and localization resources are already available.
- **Foundational (Phase 2)**: No code tasks; existing category resolver and transaction row components provide the required foundation.
- **User Story 1 (Phase 3)**: Starts immediately after confirming the existing localized category resolver is available.
- **User Story 2 (Phase 4)**: Depends on US1 so compact rows use the localized category label.
- **Polish (Phase 5)**: Depends on US1 and US2 being complete.

### User Story Dependencies

- **US1 (P1)**: Independent of other feature stories; provides localized category labels on ledger rows.
- **US2 (P2)**: Depends on US1 because the one-line row uses the localized category label.

### Dependency Graph

```mermaid
flowchart TD
  T001 --> T002 --> T003 --> T004 --> T005
```

### Parallel Opportunities

No implementation tasks are marked parallel: US2 depends on the localized row from US1, and its widget and ledger call-site changes are sequential. Final static and manual validation are kept sequential to avoid competing Flutter tool/runtime activity.

---

## Parallel Example: User Story 1

```text
Task: "T001 localize the category label in lib/screens/transactions/widgets/ledger_transaction_row.dart"
```

US1 has one focused implementation task, so there is no parallel task within this story.

## Parallel Example: User Story 2

```text
Task: "T002 add compact mode in lib/shared/widgets/transaction_list_item.dart"
Then: "T003 enable compact mode in lib/screens/transactions/widgets/ledger_transaction_row.dart"
```

T002 and T003 run sequentially: first add compact mode to the shared widget, then enable it only for the ledger caller.

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete T001 to resolve ledger category labels from the active locale.
2. Validate US1 independently using the English/Vietnamese category review in `specs/012-transaction-list-localization/quickstart.md`.
3. US1 provides localized category labels before compact layout work begins.

### Incremental Delivery

1. Complete US1 to localize category labels in the Transactions tab.
2. Complete US2 to place the localized category and amount on one line without changing Dashboard rows.
3. Complete T004 and T005 for static and manual validation.

## Notes

- No automated test tasks are included, consistent with the project constitution.
- `Transaction.amountMinorUnits`, currency formatting, transaction calculations, and persisted data are not changed.
- The compact mode must be opt-in for ledger rows; changing the shared widget's default would violate the clarified Dashboard scope.