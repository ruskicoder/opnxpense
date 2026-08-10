# Detailed Analysis of Current Codebase State: Currency & Financial Logic

## 1. Overview of Financial Architecture
In `opnxpense`, monetary values exist at multiple hierarchical levels:
1. **Global App Settings (`AppConfig`)**: Manages `currencyCode` (e.g. `VND`), `currencySymbol` (e.g. `đ`), and `_exchangeRates` map (relative to USD: `USD: 1.0`, `VND: 25400.0`, `EUR: 0.92`, etc.).
2. **Project Level (`Project`)**: Stores `budget` and `currency`. Defaults to `'VND'`.
3. **Order Level (`Order`)**: Stores `goodsTotal`, `calculatedTotal`, `currency`, `exchangeRate`, `expenses` (`List<OrderExpense>`), and `groups` (`List<ItemGroup>`). Defaults to `currency = 'VND'`, `exchangeRate = 25400.0`.
4. **Order Item Level (`OrderItem`)**: Stores `quantity` and `unitPrice`. Total is computed dynamically (`totalPrice = quantity * unitPrice`).
5. **Payment Level (`Payment`)**: Stores `amount` and `status`. Inherits currency implicitly from parent `Order`.

---

## 2. Identified Inconsistencies & Mathematical Bugs

### Critical Bug 1: Project Budget vs. Order Currency Mismatch in `getOverBudgetProjectCount`
- **Source Location**: [lib/controllers/mixins/order_mixin.dart:L230-L259](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/mixins/order_mixin.dart#L230-L259)
- **Code Trace**:
  ```dart
  double spent = projectOrdersSpent.fold(
    0.0,
    (sum, order) => sum + getOrderAmountInDefaultCurrency(order),
  );
  // ...
  if ((spent + processing + disputed) > project.budget) {
    count++;
  }
  ```
- **Flaw**: `getOrderAmountInDefaultCurrency(order)` converts order amounts into `appConfig.currencyCode`. But `project.budget` is specified in `project.currency`. If `project.currency` is `USD` ($1,000) and `appConfig.currencyCode` is `VND`, `spent` is 25,400,000 VND while `project.budget` is 1,000 USD. 25,400,000 > 1,000 leads to a false positive over-budget alert!

---

### Critical Bug 2: Unconverted Payment Records in Default Currency Conversion Options A & B
- **Source Location**: [lib/controllers/project_controller.dart:L222-L300](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart#L222-L300)
- **Code Trace**:
  ```dart
  Future<void> convertDefaultCurrencyOptionA(String oldCurrency, String newCurrency) async {
    // Converts projects...
    // Converts orders & items...
    // COMPLETELY MISSING: Payments conversion!
  }
  ```
- **Flaw**: When users change default currency globally via Option A or B, existing `Payment` records in `paymentsMap` are left unchanged. An order that was 25,400 VND with a paid payment of 25,400 VND gets converted to $1.00 USD, but its payment remains 25,400.00!

---

### Critical Bug 3: Unconverted Fixed Expenses & Item Group Expenses in Options A & B
- **Source Location**: [lib/controllers/project_controller.dart:L222-L300](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart#L222-L300)
- **Code Trace**:
  `OptionA` and `OptionB` update `order.goodsTotal`, `order.calculatedTotal`, and `item.unitPrice`. They do **not** update non-percentage `OrderExpense.value` in `order.expenses` or `order.groups`.
- **Flaw**: When `recalculateOrderTotal` is called later, `order.calculateTotal(items)` adds non-converted fixed expenses (e.g. 500,000 VND shipping) to converted items ($10.00), yielding a corrupted total of $500,010.00!

---

### Critical Bug 4: Incorrect Order Exchange Rate Multiplier Logic in Option A
- **Source Location**: [lib/controllers/project_controller.dart:L240](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart#L240)
- **Code Trace**:
  ```dart
  final orderMultiplier = newRate / order.exchangeRate;
  ```
- **Flaw**: `OptionA` converts ALL orders to `newCurrency`. However, `order.exchangeRate` was the rate at the time of order creation relative to USD (e.g. 0.92 for EUR). If `newRate` is 1.0 (USD), `orderMultiplier` becomes `1.0 / 0.92`, converting EUR to USD. But if the order was already USD (`order.currency == 'USD'`), its `order.exchangeRate` was `1.0`, so `orderMultiplier` is `1.0 / 1.0 = 1.0` (unchanged), while `project.budget` is multiplied by `1.0 / 25400`. The code mixes up order-specific exchange rates with global default rates!

---

### Critical Bug 5: Default Fallback Exchange Rate Mismatch in `Order.fromJson`
- **Source Location**: [lib/models/project_models.dart:L305](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/models/project_models.dart#L305), [L460](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/models/project_models.dart#L460)
- **Code Trace**:
  ```dart
  this.exchangeRate = 25400.0
  // ...
  exchangeRate: (json['exchangeRate'] as num?)?.toDouble() ?? 25400.0,
  ```
- **Flaw**: If an order has `currency: 'USD'`, but the JSON payload omits `exchangeRate` (common in imported or legacy JSON), it defaults to `25400.0` instead of `appConfig.getRate(currency)`. In `getOrderAmountInDefaultCurrency`, 1 USD becomes `1 * (25400 / 25400) = 1 VND`!

---

### Critical Bug 6: Payment Status State Machine Invalidation on Currency Change
- **Source Location**: [lib/controllers/mixins/payment_mixin.dart:L44](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/mixins/payment_mixin.dart#L44)
- **Code Trace**:
  ```dart
  if (hasCompleted && totalPaid >= order.totalAmount) {
    newStatus = PaymentStatus.completed;
  }
  ```
- **Flaw**: Direct comparison of `totalPaid` (sum of payment amounts) with `order.totalAmount` without validating that payments and order share the exact same currency unit or normalized base value.

---

## 3. Summary of Existing Conventions
- Architecture relies on `ChangeNotifier` (`ProjectController`) with modular mixins (`OrderMixin`, `PaymentMixin`, `ItemMixin`, `ProjectMixin`).
- Database storage uses SQLite (`DatabaseHelper`) storing JSON or columns.
- Formatting is done via `AppFormat` (`formatWithCodeAndSymbol`, `formatDual`, `currency`).
