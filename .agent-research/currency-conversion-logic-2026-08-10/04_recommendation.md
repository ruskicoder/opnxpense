# Recommended Approach & Rationale

## Recommended Option
**Approach 1: Dual-Currency Normalization & Comprehensive Cascade Engine**

## Why Approach 1 Beats the Alternatives for `opnxpense`

1. **Complete Remediation of All Financial Audit & State Machine Vulnerabilities**:
   - Ensures that currency conversion in any context (global default switch via Option A/B or order currency switch) cascades to **ALL** constituent financial elements: item unit prices, fixed order expenses, group expenses, and order payment records.
   - Fixes `getOverBudgetProjectCount` to compare values in matching currencies, eliminating false over-budget warnings on multi-currency project dashboards.
   - Eliminates corrupt calculations where USD items were summed with unconverted VND expenses ($10 + 500,000 VND = $500,010 total).

2. **Preserves Data Safety & Backward Compatibility**:
   - Requires zero database schema alterations or risky data migration scripts.
   - Maintains full compatibility with all stored SQLite records and JSON exports/imports.

3. **Grounded in Verified Financial Engineering Best Practices**:
   - Adheres to the Immutable Exchange Rate Snapshot pattern by preserving historical transaction exchange rates (`order.exchangeRate`) and applying mathematically rigorous currency ratios (`targetRate / oldRate`).
   - Introduces currency-aware precision rounding to prevent IEEE 754 floating-point drift.

---

## Action Plan for Implementation (Pending User Approval)
1. Update `Order.fromJson` and `Order` constructor to set `exchangeRate` dynamically based on `appConfig.getRate(currency)` when omitted.
2. Refactor `updateOrderCurrency` in `order_mixin.dart` to cascade conversions to `OrderExpense.value`, `ItemGroup` expenses, and `Payment.amount`.
3. Refactor `convertDefaultCurrencyOptionA` and `convertDefaultCurrencyOptionB` in `project_controller.dart` to include payments and expenses in the conversion pass.
4. Update `getOverBudgetProjectCount` in `order_mixin.dart` to normalize project budget and order spent totals into a unified target currency before comparison.
5. Update payment status checks in `payment_mixin.dart` (`recalculateOrderPaymentStatus` and `syncOrderPaymentStatuses`) to compare payment totals using currency-normalized amounts.
6. Write unit tests in `test/` verifying currency conversion accuracy, cascade updates, and payment status integrity across multi-currency scenarios.
