# UAT Audit Report — Round 3

**Project:** SmartCart  
**Audit Date:** 2026-07-03  
**Auditor:** End-user / Product Owner  
**Platform:** Android (Flutter — local SQLite, no backend)  
**Reference Design System:** `stitch_spendlogic_expressive_design_system/` (16 screen families, DESIGN.md spec)  
**Verdict: NOT ACCEPTABLE — Round 1 and 2 findings remain largely unaddressed**

---

## Executive Summary

The dev team has made cosmetic UI changes but the core business logic and UX architecture remain broken. Three rounds of testing have identified the same systemic failures:

1. **Permanent-state fallacy persists** — Delete is still gated behind narrow conditions, items cannot be edited or deleted after creation, and undo is a 4-second illusion.
2. **Payment system is broken at the validation level** — The amount field validator uses `double.tryParse` on comma-formatted text, rejecting any payment over 999. The `ListTile` inside a `DecoratedBox` triggers a Flutter framework assertion.
3. **Design system not implemented** — Every screen in `stitch_spendlogic_expressive_design_system/` shows bottom-sheet modals, selection toolbars, per-card edit/delete action icons, breadcrumbs, and quantity steppers. None of these patterns are adopted. The implementation is decorative — same widgets, different colors.
4. **Profile screen not replaced with Settings** — Still named "Profile", still has no theme toggle, currency picker, unit management, language selection, or data export. Round 2 requirements explicitly stated this change.
5. **Zero adherence to the provided design mockups** — The `stitch_spendlogic_expressive_design_system` directory contains 16 screen families with complete HTML/CSS mockups. The current Flutter code bears no resemblance to these designs.

---

## ROUND 1 FINDINGS — VERIFICATION STATUS

| # | Finding | Status | Current Evidence |
|---|---------|--------|-----------------|
| 1 | No undo / irreversible state | **UNRESOLVED** | Undo banner is a 4-second race-condition illusion (`order_detail_screen.dart:85-99`). No soft-delete. |
| 2 | Payment overpayment | **PARTIAL** | Overpayment dialog added (`create_payment_screen.dart:96-107`) but cumulative check only triggers dialog, not guard. |
| 3 | Snackbar abuse | **UNRESOLVED** | 16+ `showToast()`/`TopBanner.show()` calls still exist. No persistent inline banner widget. |
| 4 | M3 non-compliance | **UNRESOLVED** | Hardcoded `Color(0xFF...)` in every widget. `useMaterial3: true` is a lie. |
| 5 | Dashboard too heavy | **UNRESOLVED** | Same layout, same balance card, project list still below the fold. |
| 6 | Hidden actions | **PARTIAL** | Order list cards gained edit/delete icons but only for `notStarted + payment notStarted`. Items still have zero actions. |
| 7 | Locked status flow | **RESOLVED** | Status dropdown now uses `getValidNextOrderStatuses()`. But `completed`/`cancelled` are still terminal. |
| 8 | Version in snackbar | **UNRESOLVED** | Version info still in `ProfileOtherList` as a `showToast()` call. |

---

## CRITICAL: Payment System Is Broken

### 1.1 The Amount Validator Rejects All Formatted Numbers

**Severity:** CRITICAL — users cannot make any payment above 999.

**File:** `lib/views/screens/orders/create_payment_screen.dart`, lines 268-273

```dart
validator: (val) {
  if (val == null || val.trim().isEmpty) return 'Bắt buộc nhập số tiền';
  double? amount = double.tryParse(val.trim());  // BUG: val is "1,500,000"
  if (amount == null || amount <= 0) return 'Số tiền không hợp lệ';
  return null;
},
```

**Root cause:** The `CurrencyInputFormatter` (line 249) transforms user input into comma-separated format (e.g., `1500000` → `1,500,000`). The validator then calls `double.tryParse("1,500,000")` which returns `null` because Dart's parser does not accept thousands separators. The validation fails with "Số tiền không hợp lệ" for any amount ≥ 1,000.

The rest of the codebase correctly uses `CurrencyInputFormatter.extractDouble()` (defined in `lib/utils/currency_formatter.dart:32-36`) which strips all non-digit characters before parsing. This validator is the ONLY place that uses raw `double.tryParse`.

**Fix:** Replace `double.tryParse(val.trim())` with `CurrencyInputFormatter.extractDouble(val)`.

### 1.2 ListTile Background Assertion — Framework Exception

**Severity:** HIGH — visible assertion error in debug mode, may cause ink splash invisibility in release.

**File:** `lib/views/screens/orders/create_payment_screen.dart`, lines 347-392

```dart
Container(
  decoration: BoxDecoration(
    color: const Color(0xFF2C2C2E),
    borderRadius: BorderRadius.circular(12),  // PROBLEM: see below
  ),
  child: ListTile(
    // ...
  ),
),
```

**Root cause:** The `ListTile` widget paints its ink splash on the nearest `Material` ancestor. When wrapped in a `Container` with a `BoxDecoration` background color, the `ListTile`'s ink effects are masked by the `DecoratedBox`. Flutter throws:

```
ListTile background color or ink splashes may be invisible.
The ListTile is wrapped in a DecoratedBox that has a background color.
```

**Fix:** Replace the `Container` with a `Material` widget, or replace the `ListTile` with a `GestureDetector` + custom layout. Same pattern appears at `edit_payment_bottom_sheet.dart:66-86` where `ListTile` items are used inside `Column` without a wrapping `Material`.

### 1.3 Payment Amount Default Incorrect for Multi-Installment

**Severity:** HIGH — the remaining amount is calculated but the default value does not update properly when switching orders.

**File:** `lib/views/screens/orders/create_payment_screen.dart`, lines 63-73

```dart
void _updateRemainingAmount(Order? order) {
  if (order != null) {
    double totalPaid = projectController.getPaymentsForOrder(order.id)
        .where((p) => p.status == PaymentStatus.completed)
        .fold(0.0, (sum, p) => sum + p.amount);
    double remaining = order.totalAmount - totalPaid;
    if (remaining < 0) remaining = 0;
    final formatter = NumberFormat('#,###', 'vi_VN');
    _amountController.text = remaining > 0 ? formatter.format(remaining) : '0';
  }
}
```

**Issues:**
- When switching `_selectedOrder` via dropdown, `_updateRemainingAmount` recalculates remaining but `_status` is reset to the first allowed status (line 220) which may be incorrect if previous payments exist.
- The remaining amount is formatted with `NumberFormat('#,###', 'vi_VN')` which produces comma-separated output (e.g., "1,500,000"). On next validation, the same `double.tryParse` bug (Finding 1.1) causes failure.
- No validation that the new payment amount does not cause cumulative overpayment beyond the warning dialog that can be dismissed. The dialog at lines 96-107 allows the user to proceed with overpayment — it should block by default with an override option.

### 1.4 Edit Payment Bottom Sheet — Same ListTile Wrapping Issue

**Severity:** MEDIUM

**File:** `lib/views/widgets/orders/modals/edit_payment_bottom_sheet.dart`, lines 66-86

```dart
...allowedStatuses.map((status) {
  return ListTile(
    title: Text(...),
    onTap: () { ... },
  );
}),
```

The `ListTile` items inside the `Column` lack a `Material` ancestor for proper ink splash rendering. Multiple `ListTile` widgets stacked in a `Column` will produce the same assertion. The delete `ListTile` at lines 89-121 has the same issue.

---

## DELETE IS STILL GATED, NOT UNIVERSAL

### 2.1 Project Delete — Only for Completed/Cancelled

**Severity:** HIGH

**Files:**
- `lib/views/screens/projects/project_detail_screen.dart:217-249` — delete icon only visible when `project.status == ProjectStatus.completed || project.status == ProjectStatus.cancelled`
- `lib/views/screens/projects/project_list_screen.dart:243-268` — `onDelete` callback passed only for completed/cancelled

**Design requirement:** `view_projects_with_breadcrumbs/code.html` lines 112-113 show every project card with **both** edit and delete icons visible at all times, not gated by status.

### 2.2 Order Delete — Only for NotStarted + Payment NotStarted

**Severity:** HIGH

**Files:**
- `lib/views/screens/orders/order_detail_screen.dart:173-195` — delete is `null` unless `orderStatus == notStarted && paymentStatus == notStarted`
- `lib/views/widgets/cards/order_list_card.dart:144-156` — edit and delete icons shown only when `orderStatus == notStarted && paymentStatus == notStarted`

**Impact:** An order that has been moved to "Processing", "Shipping", "Failed", or any status beyond "Not Started" becomes permanently undeletable. A mistakenly created order with wrong data cannot be removed.

**Design requirement:** `order_detail_with_breadcrumbs/code.html` lines 368-379 show a contextual action panel with Add, Modify, and Delete buttons available for ALL orders regardless of status. The delete button uses a red/error color scheme to indicate destructive action but is never hidden.

### 2.3 Order Items — No Delete or Edit on Card

**Severity:** CRITICAL — complete action gap

**Files:**
- `lib/views/widgets/cards/order_item_card.dart` — no `onTap`, no `onLongPress`, no edit/delete icons. It's a read-only display widget.
- `lib/views/widgets/orders/details/order_items_list.dart` — calls `OrderItemCard(item: items[index])` with zero interactivity.

**Design requirement:** `order_detail_with_breadcrumbs/code.html` lines 273-355 show every line item with:
- A checkbox for batch selection (line 276-280)
- Line number badge (line 281)
- Quantity + count unit (line 284-287)
- Category pill (line 287)
- Item name (line 282)
- Price and total with monospaced font (lines 289-298)
- The contextual action panel (lines 358-382) provides Add, Modify, Delete as batch operations

The current implementation has **none** of these features.

**Additionally:** `edit_item_screen.dart` exists at `lib/views/screens/orders/edit_item_screen.dart` but has **no navigation path** from any screen. The `OrderItemCard` has no tap handler to reach it. The edit screen is dead code.

### 2.4 Payment Delete — Wired But Only Through Hidden Path

**Severity:** MEDIUM

**File:** `lib/views/widgets/orders/modals/edit_payment_bottom_sheet.dart:89-121`

Payments CAN be deleted, but the delete option is hidden behind a tap on the payment card → status selection bottom sheet → scroll to bottom → tap "Xóa thanh toán". This is a 4-click journey for a basic operation.

**Design requirement:** `payment_history_detail/code.html` lines 174-188 show a fixed bottom action panel with Modify and Delete buttons directly visible. The delete button is red with a trash icon, immediately actionable.

---

## PROFILE SCREEN NOT REPLACED WITH SETTINGS

### 3.1 Screen Still Named "Profile"

**File:** `lib/views/screens/profile/profile_screen.dart`

The screen is still named "ProfileScreen". The tab in `main_navigation.dart:23` still shows `ProfileScreen()`. The bottom nav label at `main_navigation.dart:103` shows a person icon.

**Design requirement:** `settings-screen/code.html` shows a full Settings screen with:
- General Preferences: Theme (AMOLED Dark/Light/System), Language (English/Vietnamese)
- Financial & Units: Currency Selection (VND/USD/EUR + all 195 countries), Display Mode (code vs symbol), Measurement System (Metric/Imperial), Manage Units of Measurement
- Data Management: Import Data, Export Data, Clear Database
- System: System Alerts toggle, Build Version, Privacy & Terms

**Current implementation:**
- `profile_screen.dart` — hardcoded `email = 'local@smartcart.app'`, `displayNameText = 'User'` (line 17-18)
- `profile_quick_actions.dart` — "Notifications" button is still a stub showing `'Tính năng đang phát triển'` toast
- `profile_other_list.dart` — version info is still shown as a toast, not inline text
- No theme toggle (no theme provider exists anywhere in the codebase)
- No currency picker (VND is hardcoded in 10+ files)
- No language selection (Vietnamese-only UI, although `flutter_localizations` is declared in `pubspec.yaml:45-46`)
- No unit management
- No data export/import
- No Settings tab in bottom navigation — still uses a person icon for "Profile"

---

## DESIGN SYSTEM NOT IMPLEMENTED

### 4.1 Breadcrumbs — Zero Adoption

**Design pattern:** Every screen in the design system shows breadcrumb navigation (Home → Projects → EXE201 → ORD-2023-889).

**Current code:** `main_navigation.dart` uses an `IndexedStack` with no breadcrumbs anywhere. `project_detail_screen.dart` uses a simple back arrow. `order_detail_screen.dart` uses `OrderDetailHeader` with back arrow.

### 4.2 Bottom Sheet Modals Not Used for CRUD

**Design pattern:** Add Item, Edit Item, Add Payment, Modify Order — all shown as bottom sheet modals with 28px top radius, drag handle, scrollable content, and footer action buttons.

**Current code:**
- `create_item_screen.dart` — implements bottom sheet (correct), but no edit item modal exists as bottom sheet
- `edit_item_screen.dart` — full-screen scaffold, not a bottom sheet
- `create_payment_screen.dart` — bottom sheet (correct form factor), but missing fields per design (no Beneficiary/Vendor, no Notes textarea, no Proof of Payment attachments with thumbnails)
- `edit_payment_bottom_sheet.dart` — only allows status change, not full edit of amount/method/date/notes
- `edit_order_screen.dart` — full-screen scaffold (design shows bottom sheet modal)

### 4.3 No Selection Toolbar on Any Screen

**Design pattern:** Every list screen shows a floating action toolbar at the bottom: Select All checkbox, "N Selected" counter, Add / Modify / Delete buttons.

**Current code:**
- `project_detail_screen.dart:456-518` — has a bare-bones selection bar for orders (green bar with count + close + delete), but this is unique to this one screen
- `project_list_screen.dart` — no selection toolbar
- `order_detail_screen.dart` — no selection toolbar for items
- `notifications_screen.dart` — no selection toolbar

### 4.4 No Quantity Stepper Widget

**Design:** `add_line_item_modal/code.html` lines 97-109 show a minus-button | number input | plus-button stepper for quantity.

**Current:** `create_item_screen.dart:120-158` uses a plain `TextFormField` for quantity with no stepper.

### 4.5 No Live Subtotal Display

**Design:** `add_line_item_modal/code.html` lines 137-143 show a "Line Subtotal" display that updates in real-time as the user types quantity × unit price.

**Current:** No subtotal display during item creation. The total is only visible after the item is saved and rendered in `OrderItemCard`.

### 4.6 Missing Variant/Type Field

**Design:** `add_line_item_modal/code.html` line 119 shows a "Variant" input field below item name (e.g., "Type 3015" for "Hex screw nut").

**Current:** `OrderItem` model (`project_models.dart:293-365`) has no `variant`, `type`, `sku`, or `specification` field. `create_item_screen.dart` has no variant input.

### 4.7 No Autocomplete Unit of Measurement

**Design:** `add_line_item_modal/code.html` line 113 shows "Count Unit" with autocomplete/suggestion behavior.

**Current:** `create_item_screen.dart:146-157` is a plain `TextFormField` with no autocomplete, no dropdown, no suggestion system, no "Add new unit" prompt. Default is hardcoded to `'Cái'` (line 23).

### 4.8 Unit of Measurement Not Preloaded

**Design requirement:** All convention units should be preloaded:
- Metric: mm, cm, m, km
- Imperial: in, ft, yd, mi
- Weight: g, kg, t, lb, oz
- Volume: ml, L, gal, fl oz
- Vietnamese counting: Cái, con, bộ, máy, chiếc, cuộn, tấm, cây, thùng, hộp, bao, túi

**Current:** No unit of measurement system exists. No UoM settings screen. No UoM database table. No autocomplete data source.

### 4.9 Settings Screen Missing All Sections

**Design:** `settings-screen/code.html` shows 6 sections with 15+ settings.

**Current (`profile_screen.dart`):** Profile header + 3 quick actions + "Other" list with version + logout. No theme, no currency, no units, no language, no data management.

### 4.10 Analytics Download Button Still Decorative

**Severity:** HIGH

**File:** `lib/views/screens/reports/analytics_screen.dart`, line 178

```dart
const Icon(Icons.download_outlined, color: Colors.white, size: 22),
```

Still no `onTap` handler. Round 1 and Round 2 both reported this. Still not fixed.

---

## ADDITIONAL FLAWS FROM DEEP CODEBASE SCAN

### 5.1 CRITICAL: Budget Parser Strips Decimal Separators

**File:** `lib/views/screens/projects/create_project_screen.dart`, lines 43-46

```dart
double.parse(budgetText.replaceAll(RegExp(r'[.,]'), ''));
```

A user entering `1.5` (1.5 million) gets `15` — a 10x undercount. Also uses `double.parse` directly without try/catch — an empty or invalid string causes an unhandled `FormatException`.

### 5.2 CRITICAL: Hardcoded Currency (VND) in 12+ Files

**Files:**
- `project_models.dart:44` — `this.currency = 'VND'`
- `create_payment_screen.dart:18-19` — `NumberFormat.currency(locale: 'vi_VN', symbol: 'đ')`
- `order_detail_screen.dart` — uses `vi_VN` formatter
- `dashboard_screen.dart` — uses `vi_VN` formatter
- `project_list_screen.dart` — uses `vi_VN` formatter
- `order_item_card.dart` — uses `vi_VN` formatter
- `payment_item_card.dart` — uses `vi_VN` formatter
- `order_list_card.dart` — uses `vi_VN` formatter
- `dashboard_project_list.dart` — uses `vi_VN` formatter
- `project_list_item_card.dart` — uses `_compactCurrency` with `đ` hardcoded
- `analytics_screen.dart` — uses `vi_VN` formatter
- `status_helpers.dart` — no currency but locale-dependent

**Impact:** The app is hard-locked to Vietnamese đồng. Users in other currencies (USD, EUR, JPY, etc.) cannot use the app. Each formatter is individually instantiated per widget (not centralized), making a single currency switch require touching 12+ files.

The design system shows a currency selector with VND/USD/EUR and a 195-country currency picker. This is entirely absent.

### 5.3 HIGH: `withOpacity()` Deprecated in 8+ Places

**Files still using deprecated `withOpacity()` instead of `withValues(alpha: ...)`:**
- `dashboard_status_row.dart` — 4 calls
- `notifications_screen.dart` — 1 call
- `order_detail_screen.dart` — 1 call
- `order_list_card.dart` — 6 calls (lines 31, 34, 38, 42, 46, 50, 56, 59, 63, 67, 71, 76)
- `dashboard_project_list.dart` — 3 calls (lines 76, 86, 87, 89, 90)
- `project_list_item_card.dart` — 3 calls

**Round 2 reported this.** Still not fixed.

### 5.4 MEDIUM: Dashboard "See All" Still a No-Op

**File:** `lib/views/screens/dashboard/dashboard_screen.dart`, line 78

```dart
_buildSectionHeader('Dự án của bạn', () {}),
```

The "xem tất cả" link navigates nowhere. Round 1 and Round 2 both reported this. Still not fixed.

### 5.5 MEDIUM: Pull-to-Refresh Still a No-Op

**File:** `lib/controllers/project_controller.dart`, lines 67-71

```dart
Future<void> refreshData() async {
  await initData();
}
```

While this now calls `initData()` (improved from Round 2's 1-second-delay no-op), `initData()` fetches ALL data from SQLite without pagination, limit, or caching optimization. For users with 100+ projects, each containing 50+ orders, this loads thousands of records synchronously.

**Files using `RefreshIndicator` with `refreshData`:**
- `dashboard_screen.dart:58`
- `project_list_screen.dart:182-183`
- `project_detail_screen.dart:274-275`

### 5.6 MEDIUM: No End-Date Validation

**File:** `lib/views/screens/projects/create_project_screen.dart` and `edit_project_screen.dart`

Neither validates that `endDate.isAfter(startDate)`. Users can set end dates before start dates.

### 5.7 MEDIUM: Global Singleton Anti-Pattern

**File:** `lib/main.dart`, line 9

```dart
final projectController = ProjectController();
```

This top-level global is imported by 15+ screens via `import '../../../main.dart'`. It couples the entire widget tree to a single mutable global, making unit testing impossible and state management opaque.

### 5.8 MEDIUM: Print Statements for Production Errors

**File:** `lib/controllers/mixins/order_mixin.dart`, line 75

```dart
print('Error uploading invoice image to Base64: $e');
```

Also `item_mixin.dart` (no error handling) and `payment_mixin.dart` (silent catch at line 180). `print()` is stripped in release builds, meaning production errors are silent.

### 5.9 LOW: No Error Handling on Any Save Operation

**Files:**
- `create_project_screen.dart` — no try/catch around `addProject()`
- `create_order_screen.dart` — no try/catch around `addOrder()`
- `create_payment_screen.dart` — no try/catch around `addPayment()`
- `edit_order_screen.dart` — no try/catch around `updateOrder()`
- `edit_item_screen.dart` — no try/catch around `updateItem()`

Any SQLite write failure causes an unhandled exception. The user sees a successful navigation but the data was not saved.

### 5.10 LOW: Zero Meaningful Tests

**File:** `test/widget_test.dart` — still the default Flutter counter scaffold test that does not exist in the app.

```dart
expect(find.text('0'), findsOneWidget);  // No "0" text in SmartCart
```

**Verdict:** Zero test coverage. Every model (`Project`, `Order`, `OrderItem`, `Payment`, `AppNotification`), every mixin (`ProjectMixin`, `OrderMixin`, `ItemMixin`, `PaymentMixin`), every screen, and every utility has no automated tests. The only test file tests a counter widget that was deleted in the initial scaffold.

---

## SEVERITY MATRIX

| Severity | Count | Criteria |
|----------|-------|----------|
| **CRITICAL** | 6 | Cannot make payments (validator bug), cannot delete items, data loss via budget parser, permanent-state lock |
| **HIGH** | 14 | Missing core CRUD (delete gates), no Settings screen (Round 2 requirement), design system not followed, no variant/unit fields, no subtotal display |
| **MEDIUM** | 12 | Deprecated API usage, no-op buttons, no end-date validation, no error handling, global singleton |
| **LOW** | 8 | Print statements, zero tests, cosmetic issues |
| **Total** | **40** | |

---

## DESIGN-TO-CODE GAP: SCREEN-BY-SCREEN VERIFICATION

| Design Screen | File | Match % | Missing Elements |
|---------------|------|---------|-----------------|
| `home_dashboard` | `dashboard_screen.dart` | 15% | No greeting, no donut chart, no alert cards, no trend indicators, no "More"/"Edit Budget" buttons, no spend allocation section |
| `view_projects_with_breadcrumbs` | `project_list_screen.dart` | 20% | No breadcrumbs, no filter tabs (All/Active/Planning/Completed), no selection toolbar on every card, no checkbox per card |
| `project_detail_with_breadcrumbs` | `project_detail_screen.dart` | 25% | No breadcrumbs, no context action panel on every card, order cards lack per-card edit/delete, no budget progress bar in header |
| `order_detail_with_breadcrumbs` | `order_detail_screen.dart` | 20% | No breadcrumbs, no checkboxes on line items, no contextual action panel, status badge not clickable, no per-line price/total display |
| `add_line_item_modal` | `create_item_screen.dart` | 30% | No quantity stepper, no variant field, no unit autocomplete, no live subtotal display, no currency toggle |
| `edit_line_item_modal` | `edit_item_screen.dart` (full page) | 10% | Not a bottom sheet, no variant field, no quantity stepper, no unit autocomplete, no subtotal display |
| `modify_order_modal` | `edit_order_screen.dart` (full page) | 15% | Not a bottom sheet, no status grid, no cost center field, no expected delivery date, no currency selector |
| `add_payment_modal` | `create_payment_screen.dart` | 25% | No vendor/beneficiary field, no notes textarea, no proof-of-payment attachments with thumbnails, no file size display, no currency selector |
| `payment_history_detail` | `edit_payment_bottom_sheet.dart` | 5% | No full transaction detail, no amount display, no method icon, no vendor, no notes, no proof-of-payment attachments, no Modify/Delete bottom panel |
| `transaction_history_with_breadcrumbs` | **Not implemented** | 0% | No transaction list screen exists at all |
| `order_reconciler` | **Not implemented** | 0% | No spreadsheet grid view exists |
| `analytics_reports_dashboard` | `analytics_screen.dart` | 15% | No donut chart, no line chart with gradient fill, no risk alert cards, no time filter pills, download button is decorative |
| `import_export_data` | **Not implemented** | 0% | No CSV/Excel import exists |
| `settings-screen` | `profile_screen.dart` | 5% | Still named "Profile", no theme, no currency, no units, no language, no data management, no system alerts, no build version display |
| `payment_success_confirmation` | **Not implemented** | 0% | No success confirmation screen after payment |

---

## REQUIRED ACTIONS (Ordered by Priority)

### P0 — Immediate Fixes (Blocking Basic Use)

1. **Fix payment validator** — `create_payment_screen.dart:270`: Replace `double.tryParse(val.trim())` with `CurrencyInputFormatter.extractDouble(val)`.
2. **Fix ListTile assertion** — `create_payment_screen.dart:352`: Wrap `ListTile` in `Material` widget or replace with `GestureDetector` + custom layout. Same for `edit_payment_bottom_sheet.dart:66-86`.
3. **Un-gate delete for all entities** — Remove status-based conditions hiding delete buttons. Every entity (Project, Order, Item, Payment) must have an accessible delete path regardless of status.
4. **Wire item edit/delete** — Add `onTap` to `OrderItemCard` that navigates to `EditItemScreen`. Add long-press or swipe-to-delete. The `EditItemScreen` exists but has no navigation path.

### P1 — Round 2 Requirements (Unaddressed)

5. **Replace Profile with Settings** — Create `SettingsScreen` with: Theme toggle (Dark/AMOLED/Light/System), Currency picker (all 195 countries), Measurement System (Metric/Imperial), Unit of Measurement management (CRUD + preloaded list), Language selection (vi/en), Data Export/Import, Build Version display, Notifications toggle.
6. **Add quantity stepper** — Replace plain `TextFormField` in `create_item_screen.dart:120-144` with minus/plus stepper.
7. **Add variant/type field** — Add `variant` field to `OrderItem` model and both create/edit screens.
8. **Add live subtotal display** — Show `quantity × unitPrice = total` below the price field, updating as user types.
9. **Add unit autocomplete** — Replace unit `TextFormField` with an autocomplete widget that suggests from a preloaded list + "Add [unit]?" prompt for new units.

### P2 — Design System Adoption

10. **Implement breadcrumbs** — Add breadcrumb navigation to all detail screens.
11. **Implement selection toolbar** — Add floating action toolbar (Select All, N Selected, Add, Modify, Delete) to Project list, Order list, and Item list.
12. **Convert full-page CRUD to bottom sheet modals** — `edit_item_screen.dart`, `edit_order_screen.dart`, `edit_project_screen.dart` should be bottom sheets.
13. **Implement settings screen per design** — Full replication of `settings-screen/code.html`.

### P3 — Infrastructure

14. **Add try/catch to all save operations** — Every `addProject()`, `addOrder()`, `addPayment()`, `updateItem()` call must have error handling with user-facing messages.
15. **Replace `print()` with structured logging** — Use `dart:developer` or a logging package.
16. **Replace global singleton with DI** — Use Provider or Riverpod for dependency injection.
17. **Write meaningful tests** — At minimum: model serialization/deserialization tests, mixin CRUD tests, validator unit tests, widget smoke tests.

---

## APPENDIX: DEAD CODE MANIFEST

| File | Dead Symbol | Line | Reason |
|------|------------|------|--------|
| `edit_item_screen.dart` | Full screen class | 7-171 | No navigation path from any widget |
| `create_order_screen.dart` | `createOrderScreen` | — | Full-page form (design says bottom sheet) |
| `edit_order_screen.dart` | `editOrderScreen` | — | Full-page form (design says bottom sheet) |
| `analytics_screen.dart` | Download `Icon` | 178 | No `onTap` handler |
| `dashboard_screen.dart` | "xem tất cả" | 78 | No-op callback `() {}` |
| `profile_quick_actions.dart` | "Notifications" | 52 | Stub toast only |
| `test/widget_test.dart` | Entire file | 1-30 | Tests non-existent counter widget |

---

*End of report — SmartCart v1.0.0 — Round 3 UAT — 03/07/2026*
