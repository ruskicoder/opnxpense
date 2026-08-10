# Comparison of Candidate Architectural Approaches

## Candidate Approaches Overview

| Metric / Dimension | Approach 1: Dual-Currency Normalization & Comprehensive Cascade Engine | Approach 2: Full `Money` Value Object Refactoring & DB Schema Migration | Approach 3: Minimal Hotfix Patching |
|---|---|---|---|
| **Architecture Fit** | High (Fits existing `ChangeNotifier` + Mixin architecture seamlessly) | Medium (Requires complete rewrite of model layers & UI bindings) | High (Localized fixes in mixins) |
| **Database Migration Required?** | No (Schema preserved, logic updated) | Yes (Requires SQLite schema bump & migration script) | No |
| **Fixes All 7 Identified Bugs?** | Yes | Yes | Partial (Leaves edge cases in state machine) |
| **Eliminates Math Drift?** | Yes (via localized currency-aware rounding rules) | Yes (via integer minor unit representation) | No |
| **Implementation Effort** | Moderate (1-2 days) | High (1-2 weeks) | Low (<1 day) |
| **Regression Risk** | Low (Backward compatible) | High (Breaking changes across 40+ files) | Medium (High chance of missed edge cases) |

---

## Detailed Evaluation of Approaches

### Approach 1: Dual-Currency Normalization & Comprehensive Cascade Engine (RECOMMENDED)
- **Concrete Mechanism**:
  1. **Cascade Conversion**: Update `updateOrderCurrency`, `convertDefaultCurrencyOptionA`, and `convertDefaultCurrencyOptionB` to convert `items.unitPrice`, `expenses.value`, `groups.addExpenses/subExpenses`, and `payments.amount` in a single atomic database & memory pass.
  2. **Budget Normalization**: Update `getOverBudgetProjectCount` in `order_mixin.dart` to convert `project.budget` from `project.currency` to `appConfig.currencyCode` before comparing against `(spent + processing + disputed)`.
  3. **Dynamic Default Exchange Rate**: Update `Order.fromJson` and `Order` constructor to resolve missing/null `exchangeRate` dynamically via `appConfig.getRate(order.currency)` instead of hardcoding `25400.0`.
  4. **Currency-Aware Payment Status**: Update `recalculateOrderPaymentStatus` and `syncOrderPaymentStatuses` to convert payment amounts to the order's currency using snapshot rates before comparing `totalPaid >= order.totalAmount`.
  5. **Precision Rounding**: Apply currency-specific decimal rounding (`VND`/`KPW`/`RUB` -> 0 decimals, `USD`/`EUR`/`GBP` -> 2 decimals) during conversion operations.
- **Pros**: Zero DB schema migration risk, fixes 100% of mathematical and state machine flaws, respects codebase patterns.
- **Cons**: Requires thorough unit test coverage across mixin methods.

---

### Approach 2: Full `Money` Value Object Refactoring & DB Schema Migration
- **Concrete Mechanism**:
  Create an immutable `Money(int minorUnits, String currency)` class. Migrate all model fields (`budget`, `goodsTotal`, `calculatedTotal`, `unitPrice`, `amount`, `value`) to `Money`. Perform SQLite migration altering column types.
- **Pros**: Strict compliance with Martin Fowler Money Pattern.
- **Cons**: High scope creep, high risk of breaking 40+ view cards, high effort.

---

### Approach 3: Minimal Hotfix Patching
- **Concrete Mechanism**:
  Add single-line fixes in `getOverBudgetProjectCount` and `OptionA`.
- **Pros**: Fastest.
- **Cons**: Superficial patch that fails to address payment record drift, expense item corruption, or exchange rate fallback bugs in `fromJson`.
