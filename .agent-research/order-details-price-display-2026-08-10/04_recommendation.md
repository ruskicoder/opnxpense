# Recommended Approach & Rationale

## Recommended Option
**Approach 1: Integrated Expense Evaluator & Constrained Responsive Dialog Layout**

## Why Approach 1 Beats the Alternatives

1. **Complete Remediation of All 3 Reported Defects**:
   - **Group Sub-Expenses Tag**: Accurately appends `(${exp.value}%)` to percentage-based group expense labels in group detail views.
   - **$0.00 Subtitle Fix**: Evaluates percentage-based expenses against order base totals (`expense.evaluate(goodsTotal)`), showing both the percentage rule (`8.0%`) and evaluated currency amount (`($86.79)`), replacing hardcoded `$0.00` placeholders.
   - **5.2px Dialog Overflow Fix**: Enforces `isExpanded: true`, `isDense: true`, and `TextOverflow.ellipsis` on `DropdownButtonFormField` widgets inside `_ExpenseEditorDialog`, eliminating `RenderFlex overflow` warnings across all locales and screen dimensions.

2. **Clean & Scalable Layout Constraints**:
   - Follows official Flutter Material layout best practices for form fields inside `AlertDialog`s and `BottomSheet`s.

---

## Action Plan for Implementation (Pending User Approval)
1. Update `lib/views/widgets/orders/details/order_items_list.dart`:
   - Include `(${exp.value}%)` in group addition and deduction expense labels.
   - Wrap expense rows in `Expanded`/`Flexible` widgets for clean line wrapping.
2. Update `lib/views/widgets/orders/details/expense_management_panel.dart`:
   - Compute `evalVal = expense.evaluate(widget.order.goodsTotal)` for percentage expenses in ListTile subtitles.
   - Add `isExpanded: true`, `isDense: true`, and `TextOverflow.ellipsis` to `_ExpenseEditorDialogState` dropdown fields.
3. Update `lib/views/widgets/orders/modals/create_item_group_bottom_sheet.dart`:
   - Ensure responsive dropdown sizing and overflow protection in group expense editor rows.
4. Execute `flutter analyze` and `flutter test` to verify zero regressions.
