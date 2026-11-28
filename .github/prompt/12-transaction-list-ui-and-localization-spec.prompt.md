# Feature Enhancement Specification: Transaction List UI Compactness & Dynamic Localization

## 1. Executive Summary
Refactor the transaction list item presentation and localization binding in the `money_logger` application. This specification ensures that transaction rows display the localized category label dynamically according to the active app language (Vietnamese/English), and optimizes the UI layout on the Transaction tab to a clean, single-line label format instead of a dual-line structure.

---

## 2. Localization & Translation Binding
* **Category Label Resolution:** Transaction items displayed in the list must resolve and render the localized category label (e.g., translating fixed category names into Vietnamese when `vi` locale is active, and English when `en` is active).
* **Localization Integration:** Leverage the existing `flutter_localizations` setup and ARB/translation dictionary keys to map category identifiers to their localized string representation dynamically, preventing hardcoded English text leakage.

---

## 3. UI Layout Refinement (Transaction Tab List Items)
* **Single-Line Strict Constraint:** Redesign the transaction list row widget (`TransactionListItem`) to display **strictly a single line** containing the category label, completely eliminating any secondary/bottom line (such as transaction notes or sub-details).
* **Visual Hierarchy & Spacing:** 
  * Maintain proper alignment between the colored icon badge, the single-line category label, and the transaction amount (right-aligned, color-coded for income/expense).
  * Handle text truncation gracefully (using `TextOverflow.ellipsis`) if the category label exceeds available horizontal space.