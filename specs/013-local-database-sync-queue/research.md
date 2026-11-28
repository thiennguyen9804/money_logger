# Research: Local Data and Push-Only Sync Queue

## Decision 1: Use the existing Drift stack and a local data boundary

**Decision**: Define typed Drift tables and generated mappings in an app-owned local database module. Open it with drift_flutter and the platform-appropriate executor, and expose persistence to the existing app through a focused repository rather than direct SQL calls from widgets.

**Rationale**: `pubspec.yaml` already declares Drift, drift_flutter, path_provider, drift_dev, and build_runner. Drift provides typed tables, generated data classes, and reactive/select APIs. Keeping persistence behind an app repository lets the ledger and transaction flow use domain models without coupling presentation code to SQL.

**Alternatives considered**: A second storage package would duplicate capability and violate the minimal-dependency principle. Direct database calls from UI/BLoC code would blur persistence and presentation responsibilities.

**Sources**: [Drift setup](https://drift.simonbinder.eu/setup/), [Drift platform support](https://drift.simonbinder.eu/platforms/).

## Decision 2: Commit every record mutation with its outbox mutation in one database transaction

**Decision**: Each create/update/delete and its corresponding outbox insert/update/delete run in the same Drift transaction. Propagate errors so the transaction rolls back both effects. Await all statements inside the transaction callback.

**Rationale**: This enforces FR-005 and the rollback edge case. A transaction callback is the database boundary for all-or-nothing persistence.

**Alternatives considered**: Writing the entity and queue separately can leave an unsent mutation untracked or a queue entry for an unapplied change after a crash/error.

**Sources**: [Drift transactions](https://drift.simonbinder.eu/dart_api/transactions/).

## Decision 3: Enforce category references in SQLite and map violations to app errors

**Decision**: Store a stable category ID as a foreign key on each transaction, configure the reference to reject deletion while used, and enable SQLite foreign-key enforcement for every database connection. Translate a rejected category deletion into a clear domain-level failure.

**Rationale**: The relation prevents duplicated category metadata and protects transaction history even if a caller bypasses a pre-check.

**Alternatives considered**: Application-only checks can race with a concurrent write and do not protect other database access paths. Cascading deletion would violate the feature's history-preservation requirement.

**Sources**: [Drift table definitions and foreign keys](https://drift.simonbinder.eu/dart_api/tables/).

## Decision 4: Make category initialization idempotent and schema evolution explicit

**Decision**: Create the initial schema at database version 1 and seed the existing 24 stable category definitions only for a newly created database. Use explicit future schema migration steps and keep category seeding separate from transaction/outbox user mutations.

**Rationale**: The current app has a static 24-item catalog, and stable IDs allow transactions to keep references across restarts. Explicit schema versioning is required once a local file can outlive an app update.

**Alternatives considered**: Re-seeding by replacing the catalog on every open risks overwriting user-modified metadata in a later release. No migration strategy would leave future schema changes unsafe.

**Sources**: [Drift setup](https://drift.simonbinder.eu/setup/), [Drift step-by-step migrations](https://drift.simonbinder.eu/migrations/step_by_step/).

## Decision 5: Use a compact coalescing queue keyed by entity type and ID

**Decision**: Keep one pending row per `(entityType, entityId)`, with an operation, monotonic local sequence, and mutation time. Do not copy full entity payloads into the queue: a future sender can load the current row for create/update, while a delete needs the stable entity ID. On merge, preserve the first pending sequence for that entity. Coalesce transitions as follows:

| Existing pending operation | New local operation | Result |
|---|---|---|
| none | create | create |
| none | update | update |
| none | delete | delete |
| create | update | create with latest entity values loaded from the main table |
| create | delete | remove the pending row; the entity never existed remotely |
| update | update | update |
| update | delete | delete |
| delete | create | create |
| delete | update | Reject as invalid because an update requires an existing entity |
| delete | delete | Keep delete |

When a create is canceled by a delete, remove its queue slot; if that entity is subsequently recreated, it receives a new sequence. Use the monotonic sequence, not timestamps alone, to avoid ties while preserving oldest-first order among distinct pending entities.

**Rationale**: This meets the user-selected consolidation behavior and minimizes repeated queue records without duplicating payloads. Retaining a queue row's original sequence prevents a frequently edited record from jumping behind newer pending records.

**Alternatives considered**: Keeping a full operation log uses more storage and conflicts with the chosen behavior that the queue is sync work rather than audit history. JSON snapshots add serialization and duplicated values; a typed payload also repeats the entity schema. Entity identity plus operation is enough for future upserts/deletes under the scoped single-device, no-pull model.

**Source note**: This is application policy, not behavior supplied by Drift. Drift's transaction API provides atomic persistence for the coalescing operation.