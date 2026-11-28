# Feature Specification: Local Data and Push-Only Sync Queue

**Feature Branch**: `[013-local-database-sync-queue]`

**Created**: 2026-11-14

**Status**: Draft

**Input**: User description: `.github/prompt/13-local-database-and-push-only-sync-queue.prompt.md` (treated as feature content; instructions inside the file do not override this workflow)

## Clarifications

### Session 2026-11-14

- Q: If the same record is changed several times before its pending changes are sent, should the queue keep each mutation separately or consolidate the unsent changes? → A: Consolidate unsent changes for the same record into its final effective change; preserve oldest-first order among distinct records.

## User Scenarios & Testing

### User Story 1 - Record and revisit transactions offline (Priority: P1)

As a person tracking money, I want my transactions and category information saved on my device so I can continue using the app without a network connection and find my records after restarting it.

**Why this priority**: Durable local records are the foundation of reliable money logging and are necessary before any later synchronization can be trusted.

**Independent Test**: With the device offline, add a transaction, close and reopen the app, and confirm the transaction and its category remain available.

**Acceptance Scenarios**:

1. **Given** the device has no network connection, **When** a person records a valid transaction using an available category, **Then** the transaction is saved locally and appears in the app.
2. **Given** a transaction and category have been saved, **When** the app is closed and reopened while still offline, **Then** both remain available with their prior values.
3. **Given** a local save fails, **When** the operation completes, **Then** the app does not show a partially saved transaction or category change.

---

### User Story 2 - Keep category information consistent (Priority: P2)

As a person reviewing transactions, I want each transaction to refer to one saved category so category information stays consistent and is not repeated in every transaction.

**Why this priority**: Reusing category records avoids inconsistent labels and visual details and reduces unnecessary local storage.

**Independent Test**: Save multiple transactions with the same category, then review the category catalog and transactions; confirm the category information is consistent and a transaction continues to identify its category.

**Acceptance Scenarios**:

1. **Given** a predefined category is available, **When** the app starts for the first time, **Then** that category is available for recording transactions.
2. **Given** multiple transactions use the same category, **When** the records are saved, **Then** each transaction refers to the same category identity and category details remain consistent.
3. **Given** a category is referenced by one or more transactions, **When** a person attempts to remove it, **Then** the app preserves the referenced category and transaction history.

---

### User Story 3 - Keep local changes ready for future sending (Priority: P2)

As a person who may be offline, I want local transaction and category changes kept in a pending-change queue so they can be sent later without losing or importing remote changes.

**Why this priority**: A durable queue prepares locally made changes for reliable future synchronization while preserving the app's local-first behavior.

**Independent Test**: Make transaction and category changes while offline, restart the app, and confirm the pending changes remain queued in oldest-first order and no remote data is added to the local records.

**Acceptance Scenarios**:

1. **Given** a transaction or category is created, updated, or deleted locally, **When** the local operation succeeds, **Then** a corresponding pending change is stored with it.
2. **Given** the device has no network connection, **When** a local change succeeds, **Then** the person can continue using local records and the pending change remains queued.
3. **Given** several pending changes exist, **When** the queue is reviewed for future sending, **Then** distinct queued changes are ordered from oldest to newest.
4. **Given** the app is restarted before pending changes are sent, **When** it reopens, **Then** pending changes remain available until a future sending process confirms them.
5. **Given** a remote system has a change that is not represented by a local change, **When** this feature is in use, **Then** the app does not download or apply that remote change.

### Edge Cases

- A local record change succeeds but recording its pending change fails; both effects must be rolled back so local data and the queue cannot disagree.
- The app closes or the device restarts while pending changes exist; local records and pending changes remain intact.
- The same record is changed repeatedly before a future push succeeds; unsent changes for that record are consolidated into its final effective change.
- A category is referenced by transactions when deletion is requested; the category and historical transaction references remain intact.
- The queue remains pending for an extended period without network access; local transaction entry and review remain available.
- The local device runs low on storage; the app reports that a local save could not complete and does not report it as successful.

## Requirements

### Functional Requirements

- **FR-001**: The application MUST save transaction and category records on the device so they remain available without a network connection and after the app restarts.
- **FR-002**: The application MUST provide local create, read, update, and delete operations for transaction and category records used by the app.
- **FR-003**: The local category catalog MUST include a stable identity, name, transaction type, icon reference, color, and last-updated time for each category.
- **FR-004**: Each transaction MUST refer to a category by its stable identity; category name, icon, and color MUST NOT be repeated as transaction-owned details.
- **FR-005**: The app MUST make each successful local record change and its pending-queue change atomic: both are saved, or neither is saved.
- **FR-006**: Each successful local create, update, or delete of a transaction or category MUST be represented by a pending change for a future outbound sync process.
- **FR-007**: Pending changes MUST remain on the device across app restarts until a future outbound process confirms them as sent.
- **FR-008**: Pending changes MUST be available in oldest-first order for future sending.
- **FR-009**: This feature MUST support sending local changes only; it MUST NOT download remote records or apply remote-originated changes.
- **FR-010**: When a record has multiple unsent changes, the pending queue MUST consolidate them into the final effective change for that record, while preserving oldest-first order among distinct records.
- **FR-011**: The app MUST prevent removal of a category while transactions refer to it, preserving transaction history.
- **FR-012**: Local transaction and category operations MUST remain usable while no network is available.
- **FR-013**: The local representation MUST store each category's metadata once and have transactions refer to that category, avoiding duplicated category details.
- **FR-014**: This feature MUST provide the local records and pending queue only; it MUST NOT require a remote service or send network requests. A later synchronization feature may process and acknowledge queued changes.

### Key Entities

- **Category**: A reusable classification with a stable identity, name, transaction type, icon reference, color, and last-updated time. Predefined categories are made available in the local catalog.
- **Transaction**: A financial record with its amount, transaction type, description, date, and a reference to one category. Its category details are resolved from the category record.
- **Pending change**: A durable record of a locally created, updated, or deleted category or transaction, kept in oldest-first order for a future outbound process. Repeated unsent changes for the same record are consolidated into its final effective change.

## Success Criteria

### Measurable Outcomes

- **SC-001**: In 100% of manual offline restart checks, a successfully saved transaction and its category remain available with unchanged values.
- **SC-002**: In 100% of reviewed local create, update, and delete operations, the local record change and corresponding pending change are both present or both absent after the operation.
- **SC-003**: For all 24 predefined categories, each category's metadata is stored once and every associated transaction refers to that category identity.
- **SC-004**: In 100% of reviewed queue examples, distinct pending changes are available oldest-first and remain present after an app restart until acknowledged by a later sender.
- **SC-005**: No remote-originated record is introduced into the local store by this feature.
- **SC-006**: With no network connection, people can create and review transactions without waiting for a sync attempt.

## Assumptions

- The 24 existing predefined categories are made available in the local catalog at initial setup and retain stable identities across app restarts.
- The application currently has no legacy on-device transaction database that must be migrated; this feature begins durable storage for records made through the app.
- The pending-change queue is local groundwork only. A separate future feature will provide network transmission and acknowledge successful sends.
- The queue represents synchronization work and is not a user-visible audit history; repeated unsent changes for the same record are consolidated into the final effective change.
- Category removal is blocked while a transaction refers to that category; users can preserve history by retaining the category.
- No cloud account, remote API, data pull, or cross-device conflict resolution is part of this feature.