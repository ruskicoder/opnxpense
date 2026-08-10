# Security, Safety, and Code-Quality Notes

## 1. Subtitle Calculation Consistency (Severity: MEDIUM)
- **Problem**: Hardcoding `0.0` for percentage-based expenses in `expense_management_panel.dart` caused the card subtitle to state `$0.00` while the order summary below calculated `+$86.79`.
- **Impact**: Confuses users about whether percentage-based fees (such as tax or shipping surcharges) are actually being added to order totals, leading to potential lack of trust in order summaries.
- **Remediation**: Use `expense.evaluate(goodsTotal)` to dynamically evaluate and display the actual currency contribution.

## 2. Layout Overflow & Localization Safety (Severity: LOW-MEDIUM)
- **Problem**: Dialog form fields with fixed text without `isExpanded` or `TextOverflow.ellipsis` break layout when localized strings (e.g. `Сложение (+)` in Russian or `Add (+)` in English) exceed default button widths.
- **Remediation**: Always set `isExpanded: true` and text truncation rules on dropdowns inside modal dialogs.
