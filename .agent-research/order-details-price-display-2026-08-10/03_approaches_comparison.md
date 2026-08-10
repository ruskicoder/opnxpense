# Comparison of Candidate Architectural Approaches

## Candidate Approaches Overview

| Metric / Dimension | Approach 1: Integrated Expense Evaluator & Constrained Responsive Dialog Layout *(RECOMMENDED)* | Approach 2: Interactive Tooltip / Popover Breakdown Overlay | Approach 3: Minimal String Patching |
|---|---|---|---|
| **Fixes Group Percentage Tag?** | Yes | Yes | Yes |
| **Fixes `$0.00` Expense Subtitle?** | Yes (computes real evaluated currency value) | Yes | No (skipped) |
| **Fixes 5.2px UI Overflow Bug?** | Yes (adds `isExpanded: true` & `TextOverflow.ellipsis`) | No | No (skipped) |
| **UX Alignment** | High (Clean Material 3 layout, clear info hierarchy) | Medium (Adds tap friction to view basic info) | Low (Incomplete fixes) |
| **Implementation Risk** | Low | Medium | Low |
| **Effort** | Low-Medium | High | Low |

---

## Detailed Evaluation of Approaches

### Approach 1: Integrated Expense Evaluator & Constrained Responsive Dialog Layout (RECOMMENDED)
- **Concrete Details**:
  1. **Group View Expenses**: Update `lib/views/widgets/orders/details/order_items_list.dart` (L435, L449) to output `${exp.name}${exp.isPercentage ? ' (${exp.value}%)' : ''}:` and wrap row children in `Expanded`/`Flexible` layouts to prevent line clipping.
  2. **Order Expense Subtitles**: Update `lib/views/widgets/orders/details/expense_management_panel.dart` (L99) to compute `double evalVal = expense.evaluate(widget.order.goodsTotal);`. If `isPercentage` is true, render `${expense.value}% (${AppFormat.formatWithCodeAndSymbol(evalVal.abs(), order.currency, symbol)})` instead of passing `0.0`.
  3. **Dialog Layout Remediation**: Update `lib/views/widgets/orders/details/expense_management_panel.dart` (L171-L197) and `lib/views/widgets/orders/modals/create_item_group_bottom_sheet.dart` (L207-L256) by adding `isExpanded: true` to dropdowns, `isDense: true` to input decorations, and `overflow: TextOverflow.ellipsis` to dropdown item text widgets.
- **Pros**: Completely resolves all 3 reported bugs with minimal code touchpoints and zero breaking side effects.

---

### Approach 2: Interactive Tooltip / Popover Breakdown Overlay
- **Concrete Details**:
  Build custom floating popovers to display breakdown math on hover/tap.
- **Cons**: Unnecessary UX complexity that hides critical expense amounts behind extra user gestures.

---

### Approach 3: Minimal String Patching
- **Concrete Details**:
  Only patch group expense name strings while leaving `$0.00` subtitle bugs and 5.2px modal overflow unresolved.
- **Cons**: Leaves user-reported UI defects unaddressed.
