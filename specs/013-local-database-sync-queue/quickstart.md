# Quickstart: Local Data and Push-Only Sync Queue

This guide validates the feature manually. The project constitution prohibits adding or maintaining automated tests.

## Prerequisites

- Flutter and Dart versions compatible with `pubspec.yaml` (`sdk: ^3.13.7`).
- Dependencies already declared in `pubspec.yaml` installed with `flutter pub get`.
- A supported target from the repository's Flutter platform directories.

## Static validation

From the repository root:

```powershell
dart format lib
flutter analyze
```

Expected: formatter reports no unexpected source changes and static analysis completes without new issues. Review the generated schema output and the final diff. Do not add or run automated test suites under the project constitution.

## Manual runtime scenarios

1. **Initial catalog and offline restart**
   - Start the app on a supported target with network disabled.
   - Confirm all 24 existing categories appear with their stable IDs mapped to the expected labels/icons.
   - Add a valid transaction, close the app fully, reopen it offline, and confirm the transaction and category remain available with unchanged values.

2. **Normalized category reference**
   - Add two transactions using the same category.
   - Inspect through the app or a read-only database viewer that both transaction rows reference the same category ID and category metadata exists once.

3. **Atomic outbox mutation**
   - Create, update, and delete a transaction through the app.
   - Inspect the local queue after each operation: exactly one pending row per affected entity, with the effective operation and FIFO sequence.
   - Cause a local persistence failure where safely reproducible (for example, a controlled invalid constraint in a development build); confirm neither the entity mutation nor its queue change is partially committed and the UI does not report success.

4. **Coalescing behavior**
   - Before any future sender runs, create then update the same transaction; confirm one create entry remains and the current transaction row has the latest values.
   - Create then delete an unsent transaction; confirm both the local row and its pending entry are absent.
   - Update then delete a previously persisted transaction; confirm a delete entry remains.
   - Change a second entity between these operations and confirm its queue position stays ordered by its first pending sequence.

5. **Category reference protection**
   - Attempt to delete a category used by a transaction.
   - Confirm the operation is rejected and both category and transaction remain available.

6. **Push-only boundary**
   - Use the feature without a configured network service.
   - Confirm local actions make no remote requests and no remote-only record is introduced.

## Expected result

Local records survive restart and work offline; category references are normalized; each successful local mutation and its queue effect commit together; pending work survives restart and is coalesced/FIFO; no network sender or pull path exists in this feature. See [data-model.md](data-model.md) for field and transition details.