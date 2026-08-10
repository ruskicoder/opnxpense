# Executive Summary: Order Details Price & Expense Display Investigation

- **Topic**: Order details price display mismatch, missing percentage indicators in group views, zero-currency subtitle bug in percentage expenses, and UI layout overflow in edit expense dialogs.
- **Date**: 2026-08-10
- **Status**: Investigation & Proposal Complete.
- **Findings Location**: `/mnt/DATA/DATA/Github/Android/SmartCart-main/.agent-research/order-details-price-display-2026-08-10/`

---

## Key Investigation Findings (Verified Codebase Locations)
1. **Missing Percentage Tag in Group Sub-Expenses View**:
   [lib/views/widgets/orders/details/order_items_list.dart:L435 & L449](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/order_items_list.dart#L435)
   `Text('${exp.name}:', ...)` prints `Special VAT:` without appending `(${exp.value}%)`.
2. **`$0.00` Subtitle Bug in Order Expenses Panel**:
   [lib/views/widgets/orders/details/expense_management_panel.dart:L99](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/expense_management_panel.dart#L99)
   Passes `0.0` to `AppFormat.formatWithCodeAndSymbol` for percentage expenses, resulting in `VAT (8.0%)` subtitles displaying `Add (+): $0.00` despite evaluating to +$86.79 in total summaries.
3. **UI Layout Overflow in Edit Sub-Expense Dialog**:
   [lib/views/widgets/orders/details/expense_management_panel.dart:L171-L197](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/expense_management_panel.dart#L171-L197)
   `DropdownButtonFormField` widgets inside half-width `Expanded` rows lack `isExpanded: true` and text truncation, triggering a `5.2 PIXELS OVERFLOW` render warning.

---

## Proposed Approaches & Recommendation
- **Approach 1 (RECOMMENDED)**: Integrated Expense Evaluator & Constrained Responsive Dialog Layout. Updates group sub-expense string formatting, dynamically evaluates percentage fee currency amounts in order expense subtitles, and enforces responsive dropdown width constraints.
- **Approach 2**: Interactive Tooltip / Popover Overlay. Custom popovers adding gesture friction to view basic expense info.
- **Approach 3**: Minimal String Patching. Incomplete fix leaving `$0.00` subtitles and 5.2px overflow unaddressed.

---

## Next Action
Waiting for user explicit approval of **Approach 1** before implementing code changes.
