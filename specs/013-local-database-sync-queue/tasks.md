---
description: "Implementation tasks for local database and push-only sync queue"
---

# Tasks: Local Data and Push-Only Sync Queue

**Input**: Design documents from `/specs/013-local-database-sync-queue/`

**Prerequisites**: `plan.md`, `spec.md`, `research.md`, `data-model.md`, `quickstart.md`

**Tests**: No automated test tasks are included. The project constitution prohibits automated tests; validation uses formatting, static analysis, code review, and manual runtime scenarios.

**Organization**: Tasks are grouped by the three user stories from `spec.md`, after shared database foundations.

## Format: `[ID] [P?] [Story] Description`

- **[P]** means the task can be done in parallel with another task in its phase because it changes separate files and has no unfinished prerequisite.
- **[Story]** maps to a user story in `spec.md`.
- Every implementation task names its repository file path.

## Phase 1: Setup

**Purpose**: Confirm the existing toolchain; do not add redundant packages.

- [X] T001 Confirm the declared persistence toolchain in `pubspec.yaml` remains Drift `^2.35.4`, drift_flutter `^0.3.1`, drift_dev `^2.35.3`, and build_runner `^2.16.2`; do not add another storage or sync dependency.

---

## Phase 2: Foundational Database Infrastructure

**Purpose**: Establish the database, normalized schema, category seed, and atomic mutation primitive required by all stories.

- [ ] T002 Define the `Categories`, `Transactions`, and `PendingChanges` Drift tables in `lib/data/local/app_database.dart`. Preserve these `Category` constraints: `id` is a stable existing ID, unique and non-empty; `label` is required, non-empty, maximum 50 characters; `type` is a required stable expense/income mapping; `iconCodePoint` is required; `iconFontFamily`, `iconPackage`, and `iconAssetPath` are nullable; `colorArgb` is a required ARGB integer seeded with `0xFF3F51B5`; `updatedAt` is required UTC epoch microseconds. Preserve these `Transaction` constraints: `id` is stable, unique, and non-empty; `sequence` is required and unique or monotonically assigned; `categoryId` is a required foreign key to `Category.id` with restrictive deletion; `description` is required, non-empty, maximum 255 characters; `amountMinorUnits` is a required positive integer; `createdAt` is required UTC epoch microseconds. Persist transaction type through its category mapping rather than duplicating category type. Preserve these `PendingChange` constraints: `sequence` is a monotonic local enqueue order; `entityType` and `operation` use stable mappings; `entityId` is a required stable identifier; `changedAt` is required UTC epoch microseconds; `(entityType, entityId)` is unique. Store no entity payload in the queue.
- [ ] T003 [P] Implement schema version 1, database opening/closing lifecycle, and SQLite foreign-key enforcement for every connection in `lib/data/local/app_database.dart`; use the existing drift_flutter setup and an application-owned persistent database path.
- [ ] T004 [P] Seed the 24 definitions from `allCategories` in `lib/data/local/category_dao.dart` on initial database creation only; preserve their stable IDs, labels, icon code points, optional SVG paths, transaction types, and the default ARGB value `0xFF3F51B5`; do not enqueue seed rows as user changes.
- [ ] T005 Generate `lib/data/local/app_database.g.dart` from `lib/data/local/app_database.dart` using the repository's build_runner command after T003 and T004.
- [ ] T006 [P] Implement domain-to-row and row-to-domain mapping for existing `Category` and `Transaction` models in `lib/data/local/category_mapper.dart` and `lib/data/local/transaction_mapper.dart`; reconstruct icon metadata without using localized labels as persisted IDs.
- [ ] T007 [P] Implement outbox coalescing in `lib/data/local/sync_queue_dao.dart` within the caller's database transaction. Keep one pending row per `(entityType, entityId)`, preserve the original sequence when merging, and apply these transitions: none+create=create; none+update=update; none+delete=delete; create+update=create; create+delete=remove pending row; update+update=update; update+delete=delete; delete+create=create; delete+update=reject; delete+delete=delete. A recreation after cancellation receives a new sequence.

**Checkpoint**: Database schema, lifecycle, seed catalog, generated accessors, mapping, and atomic queue transition helper are ready before user-story work begins.

---

## Phase 3: User Story 1 - Record and revisit transactions offline (Priority: P1)

**Goal**: Create and retrieve transactions locally while offline and after app restart, with each successful mutation committed atomically with its pending queue change.

**Independent Test**: With network disabled, save a valid transaction using a seeded category, restart the app, and confirm the transaction and category remain available with unchanged values. Cause a safe local persistence failure and confirm no partial transaction or queue mutation is reported as successful.

- [ ] T008 [US1] Implement local transaction create, read, update, and delete operations in `lib/data/local/transaction_dao.dart`; persist money as positive integer minor units and run each entity mutation with its matching `sync_queue_dao.dart` operation in the same database transaction.
- [ ] T009 [US1] Implement transaction create, read, update, delete, and stream methods in `lib/data/repositories/ledger_repository.dart`, mapping joined transaction/category rows into the existing domain `Transaction` model and propagating persistence failures without emitting success for rolled-back writes.
- [ ] T010 [US1] Initialize the database/repository and hydrate `LedgerBloc` from persisted transactions in `lib/main.dart` and `lib/blocs/ledger/ledger_bloc.dart`; route transaction submission in `lib/screens/add_transaction/add_transaction_screen.dart` through the repository so the existing offline flow persists across restarts.

**Checkpoint**: The P1 transaction entry and restart scenario is independently usable without network access.

---

## Phase 4: User Story 2 - Keep category information consistent (Priority: P2)

**Goal**: Use one persisted category row for each category, reference it from transactions, and protect categories that are in use.

**Independent Test**: Confirm the 24 seeded categories are available after restart; save multiple transactions against one category and confirm they share its stable ID; attempt to delete a referenced category through the local category operation and confirm it and transaction history remain intact.

- [ ] T011 [US2] Implement category create, read, update, and delete operations in `lib/data/local/category_dao.dart`; store each category's metadata once, enqueue its mutations atomically through `lib/data/local/sync_queue_dao.dart`, and map restrictive foreign-key failures to a clear domain error without deleting referenced history.
- [ ] T012 [US2] Load category choices from the persisted category repository in `lib/screens/category_selection/category_selection_screen.dart` and update transaction category resolution in `lib/data/repositories/ledger_repository.dart` so transactions retain only `categoryId` in storage and resolve label/icon/color from the category row.

**Checkpoint**: Category selection and transaction display use the persisted normalized catalog, and referenced categories cannot be removed.

---

## Phase 5: User Story 3 - Keep local changes ready for future sending (Priority: P2)

**Goal**: Retain local pending changes across restarts, expose deterministic oldest-first queue access, and keep this feature push-only with no network sender.

**Independent Test**: Make local transaction and category changes offline, restart the app, and inspect pending changes in sequence order. Verify coalescing for repeated changes, that pending records remain until explicitly acknowledged, and that no remote-only record or network request is introduced.

- [ ] T013 [US3] Add pending queue read and acknowledgement operations to `lib/data/local/sync_queue_dao.dart`; return rows ordered by ascending monotonic `sequence` and remove an entry only when a later sending process explicitly acknowledges its sequence.
- [ ] T014 [US3] Expose pending queue inspection and acknowledgement through `lib/data/repositories/ledger_repository.dart` for a future sender, without adding sender, networking, remote download, or UI queue controls.
- [ ] T015 [US3] Perform the queue scenarios in `specs/013-local-database-sync-queue/quickstart.md` on a supported offline app target and record the manual results in the implementation review; verify create/update/delete coalescing, restart durability, FIFO for distinct records, and no remote calls.

**Checkpoint**: The durable queue is ready for a future outbound worker, while this feature remains entirely local.

---

## Phase 6: Polish and Cross-Cutting Validation

**Purpose**: Validate the integrated feature without adding automated tests.

- [ ] T016 Run `dart format lib` and `flutter analyze`, review the complete diff against `specs/013-local-database-sync-queue/quickstart.md`, and resolve formatting or static-analysis issues without adding automated tests.

---

## Dependencies and Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: Confirms existing dependencies; no package installation or new dependency is needed.
- **Foundational (Phase 2)**: Depends on setup and blocks all user-story work.
- **User Story 1 (Phase 3)**: Depends on Phase 2.
- **User Story 2 (Phase 4)**: Depends on Phase 2 and uses the transaction/category integration established by US1 for application-level validation.
- **User Story 3 (Phase 5)**: Depends on Phase 2 plus US1 and US2 mutation integration so queue behavior covers both entity types.
- **Polish (Phase 6)**: Depends on all selected user stories.

### User Story Dependencies

- **US1 (P1)**: Starts after Phase 2; no dependency on another story.
- **US2 (P2)**: Starts after Phase 2; app-level integration and manual validation use the persisted transaction flow from US1.
- **US3 (P2)**: Starts after US1 and US2 because queue validation must cover mutations of both transactions and categories.

### Parallel Opportunities

- After T002, T003 (database lifecycle in `app_database.dart`) and T004 (category seed in `category_dao.dart`) can be authored in parallel; T005 waits for both.
- After T005, T006 (mappers in separate files) can be developed in parallel with T007 (queue coalescing in `sync_queue_dao.dart`); both depend on generated schema types but not on each other's files.
- There are no cross-story parallel tasks after foundations because US2 and US3 validation depends on the completed mutations from earlier stories.

## Parallel Example: Foundational Work

```text
After T002:
Task: T003 Configure the database lifecycle and foreign-key enforcement in lib/data/local/app_database.dart
Task: T004 Seed the predefined category catalog in lib/data/local/category_dao.dart

After T005:
Task: T006 Add category and transaction row mappers in lib/data/local/category_mapper.dart and lib/data/local/transaction_mapper.dart
Task: T007 Implement outbox coalescing in lib/data/local/sync_queue_dao.dart
```

## Implementation Strategy

### MVP First

1. Complete setup and shared foundation (T001-T007).
2. Complete US1 (T008-T010) and validate offline transaction entry plus restart persistence.
3. Stop at the P1 checkpoint for an MVP with durable local records and atomic pending changes.

### Incremental Delivery

1. Add US2 (T011-T012) to ensure persisted categories remain normalized and protected while referenced.
2. Add US3 (T013-T015) to expose and manually validate durable push-only queue behavior.
3. Run final formatting, static analysis, manual quickstart scenarios, and review (T016).

## Notes

- Every implementation task includes at least one exact repository file path and follows `- [ ] T### [P?] [Story?] Description` format.
- The constitution prohibits automated tests; no automated test tasks are present.
- Contracts are omitted because the plan defines no public API, external service, or command interface.
- Do not add remote networking or category management screens; the scope is local persistence and future sender groundwork only.