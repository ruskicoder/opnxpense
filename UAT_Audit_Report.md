# User Acceptance Test Results — SmartCart v1.0.0

**Tester:** End-user / Product Owner
**Date:** 27/06/2026
**Platform:** Android (Flutter + Firebase)
**Verdict: NOT ACCEPTABLE**

---

I sat down with the app and tried to use it like a real project manager would. It did not go well. Below is every problem I hit, ordered by how badly it blocks actual use. File paths are included so devs can jump straight to the code.

---

## 1. I CANNOT UNDO ANYTHING. AT ALL.

This is the single biggest problem. Every action in this app is permanent and irreversible.

I marked an order as "Completed" by accident — gone, no undo. I approved a payment — locked forever. I cancelled a project — immediate Firestore delete, no trash, no recovery, no soft-delete, nothing. The app treats every button press as infallible divine judgment.

Go to `lib/views/screens/orders/order_detail_screen.dart` and look at lines 236 and 153 and 184. Each one is a single line of code that mutates state directly and writes to Firestore. No "Are you sure?" No "Undo" banner. No revert path. The order mixin at `lib/controllers/mixins/order_mixin.dart` lines 29-43 just calls `.update()` on the Firestore document — no versioning, no audit trail, no soft-delete. If you mark something "Completed", the only way back is to manually edit the database.

Same problem with payments. `lib/views/screens/orders/create_payment_screen.dart` line 78 just calls `projectController.addPayment()` and pops the screen. No validation, no confirmation, no delete option later. The edit payment bottom sheet at `lib/views/widgets/orders/modals/edit_payment_bottom_sheet.dart` lines 24-44 explicitly tells you "Khoản thanh toán này đã chốt, không thể chỉnh sửa thêm" — a hard wall.

**Verdict:** This is a showstopper. Every state change needs an undo path, a confirmation dialog, and a soft-delete mechanism. Add `deleted` and `lastUpdated` fields to every model in `lib/models/project_models.dart`. Add an Undo banner (like Gmail) that appears for 5 seconds after every state change.

---

## 2. THE PAYMENTS SYSTEM HAS NO BRAKES

I created five payments of 500,000đ each on a single 500,000đ order. The app accepted every single one. No warning. No cap. No "Hey, you're overpaying by 2,000,000đ."

The root cause is in `lib/views/screens/orders/create_payment_screen.dart` lines 66-82. The `_savePayment()` method computes `_selectedOrder!.totalAmount` and sets it as the payment amount, but it NEVER checks how much has already been paid. The addPayment method at `lib/controllers/mixins/payment_mixin.dart` lines 126-142 writes to Firestore without any cumulative check. And `recalculateOrderPaymentStatus` at lines 10-73 only checks `totalPaid >= totalAmount` to decide if payment is "completed" — it never flags or rejects overpayment.

There is also no validation that payments add up exactly to the order total. If a user edits one payment amount, it should proportionally affect the remaining balance, but the update method at lines 143-159 just replaces the document without touching siblings.

**Verdict:** Critical. Fix the guard clause in `create_payment_screen.dart` to check cumulative payments against the order total before saving. If remaining <= 0, show a popup dialog (not a snackbar) warning about overpayment.

---

## 3. STOP USING SNACKBARS FOR EVERYTHING

The Android toast bar at the bottom of the screen is the app's only feedback mechanism. I counted 22 `ScaffoldMessenger.of(context).showSnackBar()` calls across the entire codebase. Version info? Snackbar. Member added? Snackbar. Order rejected? Snackbar. Error? Snackbar. Success? Snackbar. Help center — "Tính năng đang phát triển"? Snackbar.

This is lazy and user-hostile. Snackbars disappear after 4 seconds and cannot be interacted with. If I just rejected an order, I want to see a persistent confirmation I can dismiss when I'm ready, not a fleeting toast.

The worst offenders:
- `lib/views/widgets/profile/profile_other_list.dart` line 59 — the app version ("Phiên bản 1.0.0") is shown as a snackbar. An inline text would be better.
- `lib/views/widgets/profile/profile_quick_actions.dart` line 51 — "Notifications" button shows a snackbar saying the feature is being developed. No visual disabled state.
- `lib/views/screens/orders/order_detail_screen.dart` lines 156, 188, 239 — every state change is acknowledged with a snackbar instead of a persistent banner.
- `lib/views/widgets/orders/modals/edit_payment_bottom_sheet.dart` lines 14, 28, 36 — permission denials and status locks are shown as snackbars.

**Verdict:** Create a proper `SnackBarBanner` widget at `lib/views/widgets/banners/snackbar_banner.dart` that renders an inline dismissable card at the top of the screen. Use dialogs for permission errors. Use inline text for static info like version numbers. Replace all 22 calls.

---

## 4. THE UI DOES NOT MEET MATERIAL DESIGN 3

The theme at `lib/main.dart` line 26 sets `useMaterial3: true`, but then just overrides everything with hardcoded colors. The `textTheme` is explicitly removed at line 34 with a comment saying "removed to revert to the default font." Every widget in the app uses raw hex colors like `Color(0xFF6FC24B)`, `Color(0xFF11998E)`, `Color(0xFF1F2937)` instead of pulling from `Theme.of(context).colorScheme`. Material 3 is built on semantic color roles, elevation tokens, and typography scale — none of which are used here.

The gradient backgrounds (see `lib/views/widgets/dashboard/dashboard_balance_card.dart` lines 32-47, `lib/views/screens/orders/order_detail_screen.dart` lines 196-222) are proprietary and not part of M3. The FAB at `lib/views/screens/projects/project_list_screen.dart` lines 82-99 is a custom gradient container, not an M3 `FloatingActionButton`.

**Verdict:** Either disable `useMaterial3` honestly, or refactor properly. Use `ColorScheme.fromSeed` correctly with semantic roles. Remove hardcoded colors in favor of `Theme.of(context).colorScheme.primary`, `.secondary`, `.error`, `.surfaceVariant`. Re-enable the M3 typography system. Replace gradient containers with M3-compliant surfaces.

---

## 5. THE DASHBOARD WASTES HALF THE SCREEN ON DECORATION

The dashboard greets me by name, shows a giant gradient balance card with my total spend, then a status row with two numbers, and only THEN — after scrolling past about 400dp of hero content — do I get to see my actual projects. A project manager's most important data is the project list. The balance card and status row should be compact, not dominant.

`lib/views/screens/dashboard/dashboard_screen.dart` lines 61-65 renders `DashboardBalanceCard` which is 250+ dp tall (greeting + bell icon + "Total spend" label + giant number + disputed tag + "out of X budget" line). Then `DashboardStatusRow` at lines 67-70 adds another 120dp for two stat cards. The actual `DashboardProjectList` only appears at line 74, buried beneath all of it.

The balance card itself at `lib/views/widgets/dashboard/dashboard_balance_card.dart` lines 52-161 includes a greeting, notification bell with unread badge, total spend figure, optional disputed amount tag, budget line — it's a billboard, not a dashboard element.

**Verdict:** Make the balance card collapsible or significantly shorter. Move the status row inline with the project list header. The project list should be visible immediately without scrolling. Consider a two-column layout on wider screens.

---

## 6. BUTTONS AND ACTIONS ARE HIDDEN OR CONFUSING

Icons everywhere, labels nowhere. The bottom navigation at `lib/views/main_navigation.dart` lines 219-224 has five icon buttons with zero text labels. I had to guess which icon meant "Projects" and which meant "Analytics." Material 3 bottom nav is designed WITH labels for exactly this reason.

In `lib/views/screens/projects/project_detail_screen.dart` lines 183-198, there are two small icons at the top right — one for edit, one for members. No tooltip, no label, no hint they even exist until I tapped randomly. Users will miss these entirely.

The order detail screen at `lib/views/screens/orders/order_detail_screen.dart` has a hidden three-dot menu at the header that opens `OrderActionModal` (`lib/views/widgets/orders/modals/order_action_modal.dart`). That menu contains "Add Items", "Payment", and "Edit Order" — three of the most important actions for an order — and they're hidden behind a tiny icon. Most users will never find them.

Even more confusing: the payment history items at the bottom of `order_detail_screen.dart` lines 124-132 are tappable (opens `EditPaymentBottomSheet`), but the order items list at lines 118 is NOT tappable. There is no visual difference between the two. Users will tap on items and nothing happens, then tap on a payment and it works. Inconsistent.

**Verdict:** Every icon needs a tooltip and ideally a label. Add named labels to the bottom nav. Replace the hidden three-dot menu with visible action buttons or a FAB. Make the items list tappable. Give every tappable element a visual affordance.

---

## 7. STATUSES ARE LOCKED IN A LINE — NO FLUIDITY

The app forces a rigid linear path: Not Started → Pending Approval → Processing → Shipping → Completed. If I want to skip from Processing directly to Cancelled, I cannot. The UI at `lib/views/screens/orders/order_detail_screen.dart` lines 228-278 only shows a single "Mark Complete" button depending on the current status. There is no dropdown that shows all valid next transitions.

This is extra frustrating because the state machine logic ALREADY EXISTS and is correct. `lib/utils/status_helpers.dart` lines 52-94 defines `getValidNextOrderStatuses()` with all the valid transitions — but the UI never uses it as a dropdown. The data is there, the UI just ignores it.

**Verdict:** Replace the conditional "Mark Complete" / "Approve" / "Reject" buttons with a single dropdown of valid next statuses. Let the user pick from the states defined in `getValidNextOrderStatuses()`. Show a confirmation dialog before applying.

---

## 8. OTHER THINGS I NOTICED

- The app version is hidden in a SnackBar at `lib/views/widgets/profile/profile_other_list.dart` lines 59-61. It should be inline text in the tile itself — something like `subtitle: Text('Phiên bản 1.0.0')` — so users can see it at a glance without tapping.

- The currency formatter at `lib/utils/currency_format.dart` works fine, but the `currency_formatter.dart` duplicates the same logic with `intl` — two formatters doing the same thing. Pick one.

- The test file at `test/widget_test.dart` is the default Flutter counter test with zero relevance to this app. If the team claims to test, the test suite needs to be rewritten entirely.

---

## FINAL VERDICT

The app has a solid Firebase backend, a clean model layer, and the real-time sync works well. But the user-facing experience is unusable for production:

| Issue | Where to look | Fix |
|-------|--------------|-----|
| No undo/revert | `order_detail_screen.dart:153,184,236`, `order_mixin.dart:29-43` | Soft-delete + undo banner |
| Payment overpayment | `create_payment_screen.dart:66-82`, `payment_mixin.dart:126-142` | Cumulative check before save |
| 22 Snackbar abuses | All `showSnackBar()` calls across `lib/` | Replace with inline banner widget |
| M3 non-compliance | `main.dart:26-71`, every `Color()` literal | Use `Theme.of(context).colorScheme` |
| Dashboard too heavy | `dashboard_screen.dart:61-74`, `dashboard_balance_card.dart` | Compact layout, projects first |
| Hidden actions | `project_detail_screen.dart:183-198`, `order_action_modal.dart` | Labels, tooltips, FAB |
| Locked status flow | `order_detail_screen.dart:228-278` | Use `getValidNextOrderStatuses` as dropdown |
| Version in snackbar | `profile_other_list.dart:59-61` | Inline subtitle text |

Fix these and the app will be genuinely useful. Until then, I would not deploy this to real users.

---

*End of report — SmartCart v1.0.0 — 27/06/2026*
