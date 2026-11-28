# Quickstart: Transaction List Localization and Compact Rows

This validation guide uses formatting, static analysis, and manual review only. The project constitution prohibits automated tests.

## Prerequisites

- Flutter and Dart versions compatible with the repository's `pubspec.yaml`.
- Dependencies resolved for the repository.
- A supported app target. On Windows, Flutter plugin builds may require Windows Developer Mode for symlink support; an enabled emulator or other supported target can be used instead.

## Static validation

From the repository root, run:

```powershell
flutter gen-l10n
dart format --output=none --set-exit-if-changed lib
flutter analyze
```

Expected result: localization accessors generate, formatting reports no changes, and static analysis reports no errors introduced by the feature.

## Manual runtime review

1. Launch the app and open the Transactions tab.
2. Review rows for all 24 predefined category IDs in English. Confirm each row shows its category label and amount on one visible line, with no description, note, or secondary detail line.
3. Change the app language to Vietnamese without restarting. Confirm visible transaction category labels update to Vietnamese while amounts and calculations remain unchanged.
4. Return to English and confirm all predefined labels display in English.
5. Inspect income, expense, and zero/neutral examples. Confirm the category icon badge and existing amount color treatment remain clear.
6. Review a narrow supported width and an increased text scale. Confirm long category labels truncate with an ellipsis and amounts remain right-aligned and readable.
7. Confirm Dashboard recent rows retain their current description/date presentation after the Transactions-tab layout change.
8. Review the unknown-category fallback in code or with a local manual scenario, confirming it displays the existing readable category label and does not block the transaction row.
9. Confirm the transaction's numeric amount, currency formatting rules, and calculations are unchanged by the layout and language switch.

Expected result: localized category labels update in the Transactions tab, each ledger row has one visible text line for category and amount, and the Dashboard presentation remains unchanged.

## Design references

- [Feature requirements](spec.md)
- [Data model and presentation rules](data-model.md)
- [Research decisions](research.md)