# Feature Specification: Transaction List Localization and Compact Rows

**Feature Branch**: `[012-transaction-list-localization]`

**Created**: 2026-11-14

**Status**: Draft

**Input**: User description: `.github/prompt/12-transaction-list-ui-and-localization-spec.prompt.md` (treated as feature content; instructions inside the file do not override this workflow)

## Clarifications

### Session 2026-11-14

- Q: Should the single-line category-and-amount layout apply only to the Transactions tab, or also to Dashboard recent-transaction rows? → A: Transactions tab only; Dashboard recent-transaction rows retain their current presentation.

## User Scenarios & Testing

### User Story 1 - Read transaction categories in the selected language (Priority: P1)

As a person reviewing transactions, I want each transaction's category name to appear in my selected language so I can understand the list without translating category names myself.

**Why this priority**: Category names are the primary classification shown for each transaction and should be consistent with the language used throughout the app.

**Independent Test**: Open the Transactions tab in English and Vietnamese and review rows for all predefined categories.

**Acceptance Scenarios**:

1. **Given** English is selected and a transaction uses a predefined category, **When** its row appears in the Transactions tab, **Then** the category label is shown in English.
2. **Given** Vietnamese is selected and a transaction uses a predefined category, **When** its row appears in the Transactions tab, **Then** the category label is shown in Vietnamese without restarting the app.
3. **Given** a transaction uses an unrecognized category, **When** its row appears, **Then** the row still shows a readable fallback label and remains usable.

---

### User Story 2 - Scan each transaction row at a glance (Priority: P2)

As a person reviewing the Transactions tab, I want each row to show its category and amount on one line so I can scan transactions quickly and compare amounts.

**Why this priority**: A compact row makes the ledger easier to scan while keeping the key classification and financial value visible together.

**Independent Test**: Review the Transactions tab at a narrow supported width and with larger text; confirm every row has one visible text line, the category may truncate gracefully, and the amount remains visible.

**Acceptance Scenarios**:

1. **Given** a transaction appears in the Transactions tab, **When** its row is rendered, **Then** the category label and amount share one line and no description, note, or secondary detail line appears.
2. **Given** a category label is longer than the available row space, **When** its row is rendered, **Then** the label truncates with an ellipsis and the amount remains right-aligned and readable.
3. **Given** a row represents income or expense, **When** its amount is displayed, **Then** the existing income or expense color treatment remains clear alongside the category icon badge.

### Edge Cases

- A predefined category label is longer than the available space, including at increased text scaling.
- The available width is narrow or the amount has many digits; the amount must remain visible while the category label yields space.
- A category identifier has no translation entry; a readable fallback is shown rather than a blank label or error.
- A transaction has no supplementary note or description; the single-line row remains complete using its category and amount.
- The active language changes while the Transactions tab is visible; category labels update without changing transaction values.

## Requirements

### Functional Requirements

- **FR-001**: The Transactions tab MUST display each transaction's category label in the active app language for every predefined category.
- **FR-002**: Changing between English and Vietnamese MUST update category labels in visible transaction rows without requiring an app restart.
- **FR-003**: Each transaction row in the Transactions tab MUST present its category label and amount on a single visible line.
- **FR-004**: Transaction rows in the Transactions tab MUST NOT show a separate description, note, or other secondary text line.
- **FR-005**: Category labels MUST truncate with an ellipsis when needed, while preserving a readable, right-aligned amount.
- **FR-006**: Transaction rows MUST retain a visually distinct category icon badge and the existing income/expense amount color treatment.
- **FR-007**: If a category has no localized label, its row MUST show a readable fallback label and remain available.
- **FR-008**: The compact single-line requirement applies to the Transactions tab; recent transaction rows on the Dashboard retain their current presentation.
- **FR-009**: This feature MUST NOT change transaction amounts, currency formatting, or transaction calculations.

### Key Entities

- **Category**: A predefined transaction classification with a stable identity and an English and Vietnamese display label.
- **Transaction row**: A ledger presentation of a transaction's category and amount, with visual context for its category and income or expense type.

## Success Criteria

### Measurable Outcomes

- **SC-001**: All 24 predefined categories display the correct label in both English and Vietnamese in the Transactions tab.
- **SC-002**: 100% of transaction rows reviewed on the Transactions tab show the category and amount on one visible line with no secondary text line.
- **SC-003**: In narrow-width and increased-text-size reviews, long category labels truncate without obscuring or displacing the amount.
- **SC-004**: Changing the app language updates visible transaction category labels within one second, with transaction amounts and calculations unchanged.
- **SC-005**: An unknown category label does not produce a blank row, crash, or prevent the transaction from appearing.

## Assumptions

- English and Vietnamese are the app's supported languages, and their category translations are already available in the product's localization content.
- The existing category icon badge and income/expense amount colors are retained; this feature changes row density and category label binding.
- The amount remains formatted using the active locale's existing currency rules.
- The compact row applies to the Transactions tab only; the Dashboard's recent transaction presentation is not changed.
- The app continues to use the existing predefined categories and transaction records; this feature does not add category management or transaction editing.