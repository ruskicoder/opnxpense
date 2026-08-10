# Codebase Investigation: Order Details Price & Expense Display Issues

## 1. Missing Percentage Tag in Group Sub-Expenses View
- **Source Location**: [lib/views/widgets/orders/details/order_items_list.dart:L435 & L449](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/order_items_list.dart#L435)
- **Code Inspection**:
  ```dart
  // Line 435 (Add Expenses):
  Text('${exp.name}:', style: TextStyle(fontSize: 13, ...))
  
  // Line 449 (Sub Expenses):
  Text('${exp.name}:', style: TextStyle(fontSize: 13, ...))
  ```
- **Flaw**: When a group sub-expense is percentage-based (e.g., `Special VAT` at `10%`), `exp.name` is printed without `(${exp.value}%)`. As a result, the UI displays `Special VAT: + 37.41 đ` instead of `Special VAT (10%): + 37.41 đ`.

---

## 2. `$0.00` Subtitle Bug in Order Expenses Panel
- **Source Location**: [lib/views/widgets/orders/details/expense_management_panel.dart:L98-L99](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/expense_management_panel.dart#L98-L99)
- **Code Inspection**:
  ```dart
  title: Text('${expense.name} ${expense.isPercentage ? '(${expense.value}%)' : ''}'),
  subtitle: Text('${expense.operant == '-' ? AppLocalizations.tr(context, 'sub_operant') : AppLocalizations.tr(context, 'add_operant')}: ${AppFormat.formatWithCodeAndSymbol(expense.isPercentage ? 0.0 : expense.value, widget.order.currency, AppFormat.getSymbol(widget.order.currency))}'),
  ```
- **Flaw**: For percentage-based expenses, line 99 forces `0.0` as the amount passed to `AppFormat.formatWithCodeAndSymbol`. This causes cards to render `VAT (8.0%)` with subtitle `Add (+): $0.00` despite the fee generating +$86.79 in the total breakdown below!

---

## 3. UI Layout Overflow in Edit Sub-Expense Dialog
- **Source Location**: [lib/views/widgets/orders/details/expense_management_panel.dart:L171-L197](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/expense_management_panel.dart#L171-L197)
- **Code Inspection**:
  ```dart
  Row(
    children: [
      Expanded(
        child: DropdownButtonFormField<String>(
          value: _operant,
          items: [
            DropdownMenuItem(value: '+', child: Text(AppLocalizations.tr(context, 'add_operant'))),
            DropdownMenuItem(value: '-', child: Text(AppLocalizations.tr(context, 'sub_operant'))),
          ],
          decoration: InputDecoration(labelText: AppLocalizations.tr(context, 'expense_type_label')),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: DropdownButtonFormField<bool>( ... ),
      ),
    ],
  )
  ```
- **Flaw**: `DropdownButtonFormField` inside half-width `Expanded` containers lacks `isExpanded: true`, and the `Text` widgets inside `DropdownMenuItem` lack `overflow: TextOverflow.ellipsis`. When localized strings like `Add (+)` or `Cộng (+)` are rendered alongside input decoration borders and drop-down arrows, the total width exceeds the container boundary, triggering a `5.2 PIXELS OVERFLOW` error.
