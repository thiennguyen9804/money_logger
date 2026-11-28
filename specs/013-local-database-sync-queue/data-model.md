# Data Model: Local Data and Push-Only Sync Queue

The SQLite database is the source of truth for local transaction and category records. Domain model mapping remains in the repository layer. Persist currency amounts as integer minor units and date/time values as UTC epoch microseconds; keep enum values stable through explicit conversion functions rather than relying on display labels.

## Category

| Field | Storage | Rules |
|---|---|---|
| `id` | TEXT primary key | Stable existing ID; unique and non-empty. Seed IDs such as `expense-fuel` and `income-salary` are preserved. |
| `label` | TEXT | Required, non-empty, maximum 50 characters; currently seeded in English. |
| `type` | INTEGER | Required stable expense/income mapping. |
| `iconCodePoint` | INTEGER | Required Material icon code point. |
| `iconFontFamily` | TEXT nullable | Preserve Material icon family when needed to reconstruct `IconData`. |
| `iconPackage` | TEXT nullable | Preserve package metadata when needed to reconstruct `IconData`. |
| `iconAssetPath` | TEXT nullable | Optional bundled SVG asset path. |
| `colorArgb` | INTEGER | Required ARGB integer. Seed current categories with the existing app color seed `0xFF3F51B5` (`Colors.indigo`); keep icon rendering theme-aware until per-category colors are defined. |
| `updatedAt` | INTEGER | Required UTC epoch microseconds. |

The database is seeded from `allCategories` in `lib/models/category_list.dart` on initial creation. Existing definitions have stable IDs and icon/path values. Category metadata is stored once and resolved for transaction views.

## Transaction

| Field | Storage | Rules |
|---|---|---|
| `id` | TEXT primary key | Stable unique non-empty transaction ID. |
| `sequence` | INTEGER | Required local ordering value used by existing ledger ordering; unique or monotonically assigned. |
| `categoryId` | TEXT foreign key | Required reference to `Category.id`; deletion is restricted while referenced. |
| `description` | TEXT | Required and non-empty; maximum 255 characters, matching `TransactionDraft` guidance. |
| `amountMinorUnits` | INTEGER | Required positive integer; amount remains absolute and transaction type determines sign in summaries. |
| `createdAt` | INTEGER | Required UTC epoch microseconds. |

Transaction type and category icon/label are resolved through the referenced category. If the current domain model continues to expose `type`, the repository maps it from the category and validates consistency on writes; the database does not duplicate category type. Transactions have a many-to-one relationship to Category.

## PendingChange (outbox)

| Field | Storage | Rules |
|---|---|---|
| `sequence` | INTEGER primary key | Monotonic local enqueue order; used for deterministic FIFO across distinct entities. |
| `entityType` | INTEGER | Stable mapping for category or transaction. |
| `entityId` | TEXT | Required stable identifier of the affected row. |
| `operation` | INTEGER | Stable mapping for create, update, or delete. |
| `changedAt` | INTEGER | Required UTC epoch microseconds of the latest local mutation. |

Unique constraint: `(entityType, entityId)`, so only one unsent record exists per entity. The queue stores no entity payload. Upsert operations are resolved from the current entity row by a future sender; a delete uses the stable ID. This feature does not implement that sender.

### Relationships and atomicity

- Category `1` to Transaction `0..N` through `Transaction.categoryId`.
- PendingChange identifies either one Category or one Transaction. Since SQLite cannot express a foreign key to one of two entity tables, repository operations validate the entity type and ID, and enqueue/dequeue within the same database transaction as the entity mutation.
- Category deletion with references fails under restrictive FK behavior; transaction and outbox state remain unchanged.
- Every user mutation writes its entity table and pending row in one transaction. If either fails, neither change persists.

### Outbox state transitions

Coalescing is per `(entityType, entityId)`. Merging an existing row retains its `sequence` and updates `changedAt`. This preserves FIFO among distinct records while the sync operation reflects the latest effective state.

| Pending state | Local operation | Next pending state |
|---|---|---|
| none | create | create |
| none | update | update |
| none | delete | delete |
| create | update | create |
| create | delete | none (cancel unsent create) |
| update | update | update |
| update | delete | delete |
| delete | create | create |
| delete | update | invalid operation |
| delete | delete | delete |

A later create after cancellation is a new pending record with a new queue sequence. Seed creation of predefined categories is initialization, not user-originated sync work; seeding must not add 24 outbox entries.