# Executive Summary: Currency & Financial Mathematical Logic Investigation

- **Topic**: Inconsistent mathematical logic when switching currencies, exchange rate retention issues, inaccurate conversion, financial audit risks, and state machine inconsistencies in `opnxpense`.
- **Date**: 2026-08-10
- **Status**: Investigation & Proposal Complete.
- **Findings Location**: `/mnt/DATA/DATA/Github/Android/SmartCart-main/.agent-research/currency-conversion-logic-2026-08-10/`

---

## Key Investigation Findings (Verified Code Base Locations)
1. **`getOverBudgetProjectCount` Currency Mismatch**:
   [lib/controllers/mixins/order_mixin.dart:L230-L259](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/mixins/order_mixin.dart#L230-L259)
   Compares total order spending (converted to global default currency) directly against `project.budget` (which remains in `project.currency`). Causes false over-budget alerts when default currency and project currency differ.
2. **Unconverted Payments in Global Currency Conversion Options A & B**:
   [lib/controllers/project_controller.dart:L222-L300](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart#L222-L300)
   When global default currency is converted via Option A or B, projects, orders, and item unit prices are converted, but `paymentsMap` (`Payment.amount`) is completely skipped. Corrupts payment balances and payment status checks.
3. **Unconverted Fixed Expenses & Groups in Global & Order Currency Conversions**:
   [lib/controllers/project_controller.dart:L222-L300](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart#L222-L300), [lib/controllers/mixins/order_mixin.dart:L55-L127](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/mixins/order_mixin.dart#L55-L127)
   Global conversions fail to convert `OrderExpense.value` and item group expenses, leading to hybrid-currency calculations (e.g. $10 item total + 500,000 VND shipping = $500,010.00).
4. **Hardcoded Fallback Rate Magic Number in `Order.fromJson`**:
   [lib/models/project_models.dart:L460](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/models/project_models.dart#L460)
   Hardcodes `25400.0` as fallback exchange rate when deserializing orders without an explicit rate, causing USD/EUR orders to be converted as VND (25,400x error).
5. **Currency-Agnostic Payment Status Verification**:
   [lib/controllers/mixins/payment_mixin.dart:L44](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/mixins/payment_mixin.dart#L44)
   `totalPaid >= order.totalAmount` compares raw payment amounts against order totals without currency normalization.

---

## Proposed Approaches & Recommendation
- **Approach 1 (RECOMMENDED)**: Dual-Currency Normalization & Comprehensive Cascade Engine. Refactor conversion methods in `OrderMixin` and `ProjectController` to cascade updates atomically across items, expenses, groups, and payments, while normalizing project budgets and payment status evaluations. No DB schema changes required.
- **Approach 2**: Full `Money` Value Object Refactoring & Database Schema Migration. High-effort breaking change requiring column type changes across SQLite and 40+ view files.
- **Approach 3**: Minimal Hotfix Patching. Superficial patch leaving underlying state machine bugs unaddressed.

---

## Next Action
Waiting for user explicit approval of **Approach 1** before implementing code changes.
