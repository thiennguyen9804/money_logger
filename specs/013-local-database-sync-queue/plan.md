# Implementation Plan: Local Data and Push-Only Sync Queue

**Branch**: `[013-local-database-sync-queue]` | **Date**: 2026-11-14 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/013-local-database-sync-queue/spec.md`

## Summary

Persist categories and transactions locally in normalized SQLite tables using the Drift dependencies already declared by the Flutter app. Route local mutations through a repository that commits the record change and its compact, coalescing outbound queue entry atomically. Seed the existing 24 stable category definitions on database creation and load persisted transactions into the existing ledger flow. This feature creates no network sender or remote integration.

## Technical Context

**Language/Version**: Dart SDK `^3.13.7` with the repository's Flutter SDK.

**Primary Dependencies**: Flutter, Drift `^2.35.4`, drift_flutter `^0.3.1`, path_provider `^2.1.6`; code generation via drift_dev `^2.35.3` and build_runner `^2.16.2`. These dependencies are already declared in `pubspec.yaml`.

**Storage**: Local SQLite database opened through drift_flutter in the application documents directory. Persist database schema version 1 and add explicit migration steps for future schema versions.

**Testing**: No automated tests may be added or maintained under the project constitution. Validate with formatting, `flutter analyze`, code review, and manual runtime scenarios in [quickstart.md](quickstart.md).

**Target Platform**: Flutter targets present in the repository: Android, iOS, Windows, Linux, macOS, and web. Database setup must use the supported Drift/drift_flutter executor for each shipped target and preserve a single database lifecycle per app process.

**Project Type**: Flutter client application.

**Performance Goals**: Local reads and writes must not wait for network access; normal CRUD should complete without perceptible delay for the app's current single-user dataset. Queue selection must return the oldest distinct pending records first.

**Constraints**: Store money in integer minor units; transactions reference categories by stable ID; transaction and queue writes are atomic; referenced categories cannot be deleted; queue operations are coalesced per record; no remote calls or downloads; no automated test additions.

**Scale/Scope**: 24 predefined category rows plus user-created transaction rows and one pending queue row per distinct entity with unsent work. No sync worker, server API, account model, or category editing UI is added.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- **Clean Code**: PASS. Keep schema, database access, repository mapping, and BLoC/UI responsibilities separate and follow existing Dart conventions.
- **Simple UX**: PASS. Preserve existing transaction flows; report persistence failures clearly and do not show an unsaved mutation as complete.
- **Responsive Design**: PASS. No new screen or responsive layout is introduced.
- **Minimal Dependencies**: PASS. Drift, drift_flutter, path_provider, drift_dev, and build_runner already exist in `pubspec.yaml`; do not add another storage or sync package.
- **No Automated Testing**: PASS with a required constraint. Do not add test suites or test files; use formatter, analyzer, review, and manual runtime validation.
- **Technology Constraints**: PASS. Flutter/Dart versions remain governed by the existing `pubspec.yaml`.
- **Data safety**: PASS. Use a database transaction for each record-plus-outbox mutation and enforce category references with SQLite foreign keys.

No constitution violations require complexity exceptions.

## Phase 0: Research Decisions

See [research.md](research.md) for primary-source findings. The selected design uses Drift's typed schema and transaction API, enables SQLite foreign-key enforcement, seeds categories idempotently during initial creation, and uses a monotonic local queue sequence for FIFO ordering. Outbox coalescing is defined in the data model and retains the original queue position when merging changes for an entity.

## Phase 1: Design

- [Data model](data-model.md): Category, Transaction, and PendingChange records; relationships, validation, and queue transitions.
- [Quickstart](quickstart.md): setup, static validation, and manual end-to-end scenarios.
- **Contracts**: Not applicable. This is an internal Flutter application feature with no public API, external service, or command interface.

### Integration Boundaries

- Add the database schema and connection under `lib/data/local/`.
- Add DAOs or focused database accessors and a repository under `lib/data/` to map persisted rows to existing domain models.
- Seed the 24 definitions exported by `lib/models/category_list.dart`; preserve their IDs (for example `expense-fuel`) and icon asset paths.
- Replace the in-memory-only ledger bootstrap and mutation path with repository-backed loading and writes. Keep the BLoC responsible for presentation state, not SQL.
- Keep the future sender outside this feature. The pending queue is durable local groundwork and has no network behavior here.

### Project Structure

#### Documentation (this feature)

```text
specs/013-local-database-sync-queue/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── checklists/
│   └── requirements.md
└── tasks.md                 # Produced by speckit-tasks
```

#### Source Code (repository root)

```text
lib/
├── data/
│   ├── local/
│   │   ├── app_database.dart
│   │   ├── app_database.g.dart       # Drift-generated
│   │   ├── category_dao.dart
│   │   ├── transaction_dao.dart
│   │   └── sync_queue_dao.dart
│   └── repositories/
│       └── ledger_repository.dart
├── blocs/ledger/                    # Existing ledger state integration
├── models/                          # Existing domain models and category catalog
└── main.dart                        # Database/repository lifecycle wiring
```

**Structure Decision**: Extend the existing single Flutter application with a `lib/data/` boundary. Store Drift schema/access code in `lib/data/local/` and app-facing persistence operations in `lib/data/repositories/`; retain existing `lib/models/`, `lib/blocs/`, and screens.

## Complexity Tracking

No violations.