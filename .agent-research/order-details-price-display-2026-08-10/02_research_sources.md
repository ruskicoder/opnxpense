# External Research & Flutter UI Best Practices

| Source Citation | Authoritative Focus | Key Standard / Pattern Verified |
|---|---|---|
| Flutter API: `DropdownButtonFormField` & `isExpanded` | Layout Constraints in Dialogs | In constrained containers like `AlertDialog` or `Row`, `DropdownButtonFormField` requires `isExpanded: true` and `overflow: TextOverflow.ellipsis` on `Text` items to prevent layout overflow errors (`RenderFlex overflowed by N pixels`). |
| Material 3 Expressive Financial Breakdown Specifications | UX/UI Financial Display | Percentage-based fees (taxes, VAT, service charges) in line items and summary views should clearly indicate both the percentage rule (e.g. `(10%)`) and the resulting absolute calculated currency value (e.g., `$86.79`). Subtitles should never render placeholder `$0.00` when valid fee calculations exist. |

---

## Technical Insights
1. **Dynamic Currency Evaluation**: Subtitles for percentage-based expenses in `ExpenseManagementPanel` should evaluate against the order base goods total (`expense.evaluate(order.goodsTotal)`), dynamically displaying both the rule (`8.0%`) and evaluated amount (`($86.79)`).
2. **Standardized Line Item Label Formatting**: Group sub-expenses in `OrderItemsList` must use standardized label formatting: `${exp.name}${exp.isPercentage ? ' (${exp.value}%)' : ''}:`.
3. **Responsive Dialog Layout**: All `DropdownButtonFormField` widgets inside modals must set `isExpanded: true` with text clipping (`TextOverflow.ellipsis`) to accommodate localized strings across screen sizes.
