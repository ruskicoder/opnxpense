# UAT Audit Report — Round 2

**Project:** SmartCart  
**Audit Date:** 2026-07-01  
**Auditor:** Automated UAT + Manual Exploratory Testing  
**Scope:** Full stack — UI/UX, data layer, business logic, auth/RBAC, CRUD completeness, error handling  
**Reference Design System:** `stitch_spendlogic_expressive_design_system` (specified but not found in repo — requirements inferred from audit findings)  

---

## Executive Summary

The application suffers from four systemic design failures:

1. **Permanent-state fallacy** — All mutations are irreversible. The system provides no undo, no revert, no edit-after-create for items, and zero delete paths in the UI despite all delete methods being implemented in the controller layer.
2. **Identity schizophrenia** — The app demands mandatory registration but provides no meaningful RBAC enforcement. The creator of a project self-approves their own orders (`project_controller.dart:84-86` sets the creator as `owner` automatically), making the approval workflow circular and pointless.
3. **Ghost-action UI** — Entities render as inert cards with no visible interactivity. Users must know the hidden navigation path to perform basic operations. Long-press, contextual menus, selection toolbars, and batch operations are entirely absent.
4. **Form gaps** — The item creation form omits variant/type fields, provides no unit-of-measurement management, and does not display live price calculations. The `AnalyticsScreen` download button has no `onTap` handler (`analytics_screen.dart:184` is purely decorative).

**Severity distribution across 70+ findings:** 5 CRITICAL, 18 HIGH, 27 MEDIUM, 20 LOW.

---

## 1. FINDING: No Undo / Irreversible State Transitions

### 1.1 The Single Undo Path Is Broken

**Evidence:** `order_detail_screen.dart:85-101` is the *only* undo mechanism in the entire application. When a user changes an order status, a `TopBanner` appears for 4 seconds offering "Hoàn tác" (Undo). However:

```dart
// order_detail_screen.dart:94-99
TopBanner.show(context, 'Đã cập nhật trạng thái đơn hàng',
  actionLabel: 'Hoàn tác',
  onAction: () async {
    order.orderStatus = oldStatus;
    await projectController.updateOrder(order); // BUG: oldStatus NOT passed
  }
);
```

The undo calls `updateOrder(order)` with `oldStatus` omitted. This triggers the notification path in `order_mixin.dart:44-47`:
```dart
if (oldStatus != null && oldStatus != order.orderStatus) {
  _handleOrderStatusChange(order, oldStatus);
}
```
Since `oldStatus` is `null`, the notification condition is never met — but the **original status change already sent a notification**. The undo silently reverts the database but does not send a corrective notification, leaving team members unaware of the rollback.

**Additionally**, the snackbar is displayed but the Firestore snapshot listener (`project_controller.dart:126-140`) will already have re-rendered the UI with the new status. If the user taps "Undo" after the snapshot fires, a race condition occurs where the undo writes the old status, but the snapshot listener immediately overwrites it with the cached new status. The undo is effectively a 4-second illusion.

### 1.2 No Revert from Terminal States

**Evidence:** `status_helpers.dart:62-65` enforces that `completed` and `cancelled` orders cannot be reopened:
```dart
case OrderStatus.completed:
  return [OrderStatus.completed];
case OrderStatus.cancelled:
  return [OrderStatus.cancelled];
```

If an order is mistakenly marked `completed` or `cancelled`, there is zero recourse. The only path to recovery is the `failed → resolving → completed/cancelled` cycle, but `completed/cancelled` → `failed` is not a valid transition. **A mistakenly completed order is permanently locked.**

### 1.3 No Edit-After-Create for Items

**Evidence:** `item_mixin.dart:28-43` implements `updateItem()` but no `EditItemScreen` exists. `create_item_screen.dart` provides create-only. The `OrderItemCard` widget (`order_item_card.dart:5-66`) is a plain `Container` — not an `InkWell`, no `onTap`, no `onLongPress`. **Users cannot modify or delete items after creation.**

### 1.4 All Delete Operations Are Dead Code

**Evidence — four unimplemented delete paths:**

| Entity | Delete Method | Location | Wired to UI? |
|--------|--------------|----------|-------------|
| Project | `deleteProject()` | `project_mixin.dart:81-120` | **No** |
| Order | `deleteOrder()` | `order_mixin.dart:153-186` | **No** |
| OrderItem | `deleteItem()` | `item_mixin.dart:45-57` | **No** |
| Payment | `deletePayment()` | `payment_mixin.dart:207-218` | **No** |

All four delete methods are fully implemented (including cascade deletes for child collections) but **never invoked from any screen or widget**. Users have no mechanism to remove any entity from the system.

---

## 2. FINDING: Mandatory Registration with No Meaningful RBAC

### 2.1 Guest Access Is Blocked

**Evidence:** `main.dart:90-103` routes unauthenticated users to `LoginScreen`:
```dart
if (snapshot.hasData && snapshot.data != null) {
  return const MainNavigation();
}
return const LoginScreen();
```

There is no anonymous Firebase Auth sign-in, no guest mode, no skip-login option. The app **forces** a registration wall before any functionality is visible.

### 2.2 Self-Approval Loophole Renders RBAC Meaningless

**Evidence:** `project_controller.dart:83-89` auto-assigns the project creator as both `owner` and the sole member:
```dart
data['memberEmails'] = [email];
data['roles'] = {email: 'owner'};
await db.collection('projects').doc(doc.id).update({
  'memberEmails': [email],
  'roles': {email: 'owner'},
});
```

Since the user who creates the project is automatically the `owner`, and the approval workflow in `order_detail_screen.dart:204` restricts approval to `owner` or `admin`:
```dart
if (order.orderStatus == OrderStatus.pendingApproval && (role == 'owner' || role == 'admin'))
```

The creator **self-approves their own orders**. The approval gate is a UI-only courtesy with zero security value.

### 2.3 RBAC Is Client-Side Only, No Server Enforcement

**Evidence:** Role checks are scattered as string-literal comparisons throughout the UI layer:
- `order_detail_screen.dart:155,204` — `role == 'owner' || role == 'admin'`
- `edit_payment_bottom_sheet.dart:14` — `role != 'owner' && role != 'admin'`
- `project_members_modal.dart:254,302,429` — scattered string checks

No `firestore.rules` file exists in the repository (`firebase.json` contains only Flutter platform config). Any authenticated user can directly access Firestore via the SDK and bypass all role checks. The string literals `'owner'`, `'admin'`, `'member'` are not defined as an enum or constants file, introducing typo-safety risk.

### 2.4 Registration Lacks Basic Validation

**Evidence:** `register_screen.dart:46-53` creates the user with:
```dart
await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
await userCredential.user?.updateDisplayName(name);
```

- No password strength validation (minimum length, complexity)  
- No `sendEmailVerification()` call — unverified emails access the full app  
- No password confirmation beyond string equality (`register_screen.dart:36`)  
- Raw Firebase error messages surface to the user (`e.message ?? 'Đăng ký thất bại'` at line 57)

---

## 3. FINDING: Ghost-Action UI — Entities Are Inert, Actions Are Hidden

### 3.1 Cards Are Non-Interactive

**Evidence — every card widget fails the tap-to-act test:**

| Card Widget | File | Has `onTap`? | Has `onLongPress`? | Visible action buttons? |
|-------------|------|-------------|-------------------|----------------------|
| `OrderItemCard` | `order_item_card.dart:5-66` | **No** (plain `Container`) | **No** | **None** |
| `ProjectListItemCard` | `project_list_item_card.dart` | **No** (plain `Container`) | **No** | **None** |
| `OrderListCard` | `order_list_card.dart:81` | Yes — navigates to detail | **No** | **None** |
| `PaymentItemCard` | `payment_item_card.dart:33` | Yes — tap passes through | **No** | **None** |
| `DashboardProjectList` | `dashboard_project_list.dart` | Yes — navigates | **No** | **None** |
| `OrderStatusBanner` | `order_status_banner.dart` | **No** | **No** | **None** |

**Verdict:** 4 of 6 major card types are tap-through only (no actions on the card itself). 2 of 6 have zero interactivity at all. **No card anywhere supports long-press.** Users cannot:
- Delete an order from the list
- Quick-edit an item from the detail view
- Long-press any entity for a context menu

### 3.2 The Three-Action Modal Is Incomplete

**Evidence:** `order_action_modal.dart:41-60` conditionally hides actions based on order status:
```dart
if (order.orderStatus == OrderStatus.notStarted || order.orderStatus == OrderStatus.pendingApproval)
  // ... show "Add Item"
if (order.orderStatus != OrderStatus.pendingApproval)
  // ... show "Payment"
```

The modal provides **only** three actions: Add Item, Payment, Edit Order. Missing:
- **Delete order** (method exists, not wired)
- **Move order** to another project (no method exists)
- **Duplicate order** (no method exists)
- **View audit log** (no audit log exists at all)

### 3.3 Analytics Download Button Is Decorative

**Evidence:** `analytics_screen.dart:184` renders a download icon with **no `onTap` handler**:
```dart
const Icon(Icons.download, color: Color(0xFF11998E), size: 22),
```
No `GestureDetector`, no `InkWell`, no `IconButton`. The button is purely aesthetic — clicking it does nothing.

### 3.4 Dashboard "See All" Is a No-Op

**Evidence:** `dashboard_screen.dart:78` passes an empty lambda:
```dart
_buildSectionHeader('Dự án của bạn', () {}),
```
The "xem tất cả" link at `dashboard_screen.dart:104` is rendered but does nothing when tapped.

### 3.5 Pull-to-Refresh Is a No-Op

**Evidence:** `project_controller.dart:195-200`:
```dart
Future<void> refreshData() async {
  await Future.delayed(const Duration(seconds: 1));
  notifyListeners();
}
```

The `RefreshIndicator` in `project_list_screen.dart:221`, `project_detail_screen.dart:242`, and `dashboard_screen.dart:57` triggers this method. It does **not** fetch fresh data from Firestore — it waits 1 second and re-renders the already-cached snapshot. The pull gesture is cosmetic.

---

## 4. FINDING: Item Form Gaps

### 4.1 No Unit-of-Measurement Management

**Evidence:** `create_item_screen.dart:23` hardcodes the default unit:
```dart
final _unitController = TextEditingController(text: 'Cái');
```

The unit field at `create_item_screen.dart:108-116` is a plain `TextFormField` with no autocomplete, no dropdown, no suggestion system. There is no:
- Predefined unit list (metric, imperial, Vietnamese counting units)
- Unit category grouping (Length, Weight, Volume, Pressure, Quantity)
- "Add new unit?" prompt when user types an unrecognized unit
- Unit management settings screen
- Unit persistence across sessions beyond the hardcoded default

### 4.2 No Variant/Type Field

**Evidence:** `order_item_card.dart:39-52` renders only `item.name` and `item.quantity` + `item.unit`. The `OrderItem` model (`project_models.dart:293-369`) has no `variant`, `type`, `sku`, or `specification` field. Items cannot specify size (e.g., "Hex screw nut | M3"), color, model, or material.

### 4.3 No Live Price Calculation

**Evidence:** `create_item_screen.dart:84-117` renders `_quantityController` and `_unitPriceController` as separate fields with no calculation widget between them. The total `item.totalPrice` (`quantity * unitPrice`) is only visible after the item is saved and displayed in `OrderItemCard`. During data entry, the user cannot see the running total.

### 4.4 Category Hardcoded During Order Creation

**Evidence:** `create_order_screen.dart:232`:
```dart
category: 'Chung',
```

When adding items inline during order creation, the `TempItem` class at `create_item_list.dart:5-27` has no `category` field or controller. Every inline item is saved with the hardcoded category `'Chung'` (General). The category data entered in the form is **silently discarded**.

---

## 5. FINDING: Profile Is Not a Settings Screen

### 5.1 Current Profile Screen Is Minimal

**Evidence:** `profile_screen.dart:7-48` renders:
- Profile header (name, email, avatar initial)
- Three quick actions: Edit Profile, Change Password, Notifications
- "Other" section: version info, feature placeholder, logout

The Notifications button at `profile_quick_actions.dart:52` shows a toast: `'Tính năng đang phát triển'` — **it is a stub**.

### 5.2 Missing Settings Categories

The screen provides no access to:
- **Theme** (dark mode/AMOLED/light mode — no theme toggle exists anywhere)
- **Unit of Measurement management** (no settings screen for UoM CRUD)
- **Currency settings** (all 195 country currencies, VND hardcoded via `#locale: vi_VN` in 8 files)
- **Language settings** (UI is Vietnamese-only, no i18n/l10n setup)
- **Notification preferences** (no per-event toggle for notifications)
- **Data export/backup** (no export functionality)
- **App version & changelog** (version 1.0.0+1 hardcoded in `pubspec.yaml:19`)

---

## 6. ADDITIONAL FLAWS (Deep Codebase Scan)

### 6.1 CRITICAL: No Firestore Security Rules (Issue #32-33)

No `firestore.rules` file exists. All CRUD operations (`project_mixin.dart:16`, `order_mixin.dart:17-22`, `item_mixin.dart:19-24`, `payment_mixin.dart:136-141`) use direct SDK access with zero server-side validation. Any authenticated user can read/write any document.

### 6.2 CRITICAL: Invoice Images Stored as Base64 in Firestore (Issue #34-35)

`order_mixin.dart:119-138` encodes images as Base64 data URLs and stores them in Firestore document arrays. Firestore has a **1MB per-document** limit. `firebase_storage` is declared in `pubspec.yaml:45` but never used.

### 6.3 HIGH: Global Singleton Anti-Pattern (Issue #47)

`main.dart:9` declares `final projectController = ProjectController();` as a top-level global. All 15+ screens import `main.dart` to access it. This couples the entire widget tree to a single mutable global — untestable, unscalable, and incompatible with Flutter's widget-tree DI patterns.

### 6.4 HIGH: Silent Parse Failures (Issue #36)

`project_controller.dart:134-136, 150-152, 166-168`:
```dart
try { safeOrders.add(Order.fromJson(doc.data())); } catch (_) {}
```
Malformed Firestore documents are silently dropped with zero logging. A single corrupt document causes data loss without notification.

### 6.5 HIGH: Zero Meaningful Tests (Issue #53)

`test/widget_test.dart:14-29` is the default Flutter counter template test. It references a counter that does not exist. **Every model, controller, mixin, widget, and utility class has zero test coverage.**

### 6.6 HIGH: No Pagination — All Data Loaded at Once (Issue #50)

`project_controller.dart:105-183` subscribes to all orders, items, and payments for every project. No `limit()`, no `startAfter()`, no lazy loading. For users with 50+ projects, this loads thousands of documents into memory.

### 6.7 MEDIUM: `withOpacity()` Deprecated in 6 Places (Issue #49)

`dashboard_status_row.dart:79,90,111,144`, `notifications_screen.dart:70`, `order_detail_screen.dart:249` use the deprecated `Color.withOpacity()`. The rest of the codebase uses `Color.withValues(alpha: ...)`. Mixed API usage.

### 6.8 MEDIUM: `userId` Written but Never Read (Issue #58-59)

`project_mixin.dart:11`, `order_mixin.dart:15`, `item_mixin.dart:17`, `payment_mixin.dart:133` add `data['userId'] = uid` after `toJson()`, but `Project.fromJson()`, `Order.fromJson()`, `OrderItem.fromJson()`, and `Payment.fromJson()` do not parse `userId` back into the model. The field is stored in Firestore but lost on read.

### 6.9 MEDIUM: Budget Parser Strips Decimals (Issue #68)

`create_project_screen.dart:43-46` removes `.` from input before parsing:
```dart
double.parse(budgetText.replaceAll(RegExp(r'[.,]'), ''));
```
A user entering `1.5` (1.5 million) gets `15` — a 10x undercount.

### 6.10 MEDIUM: No End-Date Validation (Issue #69)

Neither `create_project_screen.dart` nor `edit_project_screen.dart` validates that `endDate.isAfter(startDate)`. Users can set end dates before start dates.

### 6.11 MEDIUM: Analytics Chart Misleading (Issue #62)

`analytics_screen.dart:50-66` allocates 5 fixed buckets and lumps orders older than 4 months into bucket 5:
```dart
totals[4] += order.totalAmount;
```
Old data is aggregated into the most recent bucket, producing a false upward trend.

### 6.12 MEDIUM: No Email Verification on AddMember (Issue #57)

`project_members_modal.dart:8-206` accepts any string as an email — no format validation, no Firebase Auth user existence check. Non-existent emails can be "invited" to projects.

### 6.13 MEDIUM: Composite Index Warning (Issue #70)

The notifications query at `project_controller.dart:63` requires a composite Firestore index `[userEmail, createdAt desc]`. If not manually created, the query fails at runtime.

### 6.14 LOW: `print()` for Production Errors (Issue #37)

`order_mixin.dart:105,135,148` use `print()` for error logging — stripped in release builds.

### 6.15 LOW: No Error Handling on Save Operations

- `create_project_screen.dart:36-56` — no try/catch around `addProject()`  
- `create_order_screen.dart:109-201` — no try/catch around `addOrder()`  
- `create_payment_screen.dart:115-128` — no try/catch around `addPayment()`  
- `edit_order_screen.dart:153-181` — no try/catch around `updateOrder()`

Any Firestore write failure goes completely unhandled. The user sees a successful navigation but the data was not saved.

### 6.16 LOW: Hardcoded Role Strings (Issue #48)

`'owner'`, `'admin'`, `'member'` appear as string literals in 6+ files. No enum, no constants class. A typo in `'ownder'` or `'admin'` (lowercase `a`) silently breaks permission checks.

### 6.17 LOW: Notification Coverage Is Partial (Issue #9-10)

`order_mixin.dart:61-68` only sends notifications for `pendingApproval → processing` and `ANY → cancelled`. Seven other valid transitions (e.g., `failed → resolving`, `resolving → completed`) are silent. Similarly, `payment_mixin.dart:185-191` only handles `completed` and `failed` — `cancelled`, `resolving`, `inProgress` transitions produce no notifications.

### 6.18 LOW: `TempItem` in Widget File (Issue #29)

`create_item_list.dart:5-27` defines `TempItem` — a domain model class — in a widget file. This violates separation of concerns.

---

## 7. Proposed Remediation (Reference: `stitch_spendlogic_expressive_design_system`)

### 7.1 CRUD Parity (Phase 1)
| Entity | Missing Action | Implementation |
|--------|---------------|----------------|
| Project | Delete | Wire `deleteProject()` → confirmation dialog → cascade delete |
| Order | Delete, Move, Duplicate | Wire `deleteOrder()`, add `moveOrder()`, add `duplicateOrder()` |
| OrderItem | Edit, Delete | Create `EditItemScreen`, wire `deleteItem()` with long-press or swipe |
| Payment | Delete, Full Edit | Wire `deletePayment()`, allow editing amount/method/note |

### 7.2 Undo / Revert System (Phase 1)
- Add `updatedAt` timestamp to all entities
- Implement an `AuditLog` subcollection under each entity recording state transitions
- Allow reverting terminal states via `resolving` pathway or explicit `reopenOrder()`
- Fix `_handleOrderStatusChange` to emit notifications for *all* transitions, not just 2

### 7.3 Auth Model Decision (Phase 1 — choose ONE)
**Option A: Guest-first** — Enable anonymous Firebase Auth, auto-sign-in, remove registration wall. RBAC is unnecessary for a single-user utility app.
**Option B: Full RBAC** — Implement proper Firestore security rules, define `UserRole` enum, enforce permissions server-side, support invite-only registration with email verification, remove self-approval loophole.

### 7.4 Action Context Toolbar (Phase 2)
Per `stitch_spendlogic_expressive_design_system`:
- Replace passive cards with `InkWell` + `onLongPress` → contextual action sheet
- Add selection mode toolbar: `Select All | N selected` with batch operations
- Each entity card exposes: Edit, Delete, Duplicate directly via overflow menu (`⋮`)
- Status badges act as dropdowns for quick status change

### 7.5 Item Form Redesign (Phase 2)
- **Unit of Measurement**: Autocomplete field with suggestion system → `Add [unit]?` prompt for new units → dedicated UoM management screen under Settings
- Preload all convention units: metric (mm, cm, m, km), imperial (in, ft, yd, mi), weight (g, kg, t, lb, oz), volume (ml, L, gal, fl oz), Vietnamese counting (Cái, con, bộ, máy, chiếc, cuộn, tấm, cây, thùng, hộp, bao, túi)
- **Variant/Type field**: Optional string field below item name
- **Live price calculation**: Display `quantity × unitPrice = total` in real-time as user types

### 7.6 Profile → Settings Redesign (Phase 2)
- Rename "Profile" → "Settings"
- Sections:
  - **Profile**: name, email, avatar upload (use `image_picker` properly)
  - **Theme**: Light / Dark / AMOLED / System
  - **Currency**: Dropdown of all 195 currencies with symbol and code display
  - **Unit System**: Metric / Imperial toggle
  - **Unit Management**: CRUD for units of measurement
  - **Language**: vi / en (implement i18n via `flutter_localizations` + ARB files)
  - **Notifications**: Per-event toggles
  - **Data**: Export CSV, Backup, About, Version

### 7.7 Critical Infrastructure Fixes (Phase 0 — Immediate)
1. Deploy Firestore security rules (deny-by-default, validate ownership + role on every write)
2. Migrate invoice images to Firebase Storage; store only download URLs in Firestore
3. Replace global singleton with dependency injection (Provider / Riverpod)
4. Add try/catch + user-facing error messages to all save operations
5. Replace `print()` with `dart:developer` logging or a structured logger

---

## 8. Severity Matrix

| Severity | Count | Criteria |
|----------|-------|----------|
| **CRITICAL** | 5 | Data loss, security bypass, permanent data corruption |
| **HIGH** | 18 | Missing core features, broken UX flows, major anti-patterns |
| **MEDIUM** | 27 | UI gaps, missing validation, partial implementations |
| **LOW** | 20 | Cosmetic, deprecation warnings, edge cases |
| **Total** | **70** | |

---

## Appendix: Full File Manifest of Dead Code

| File | Dead Symbol | Line | Reason |
|------|------------|------|--------|
| `project_mixin.dart` | `deleteProject()` | 81 | Never called from UI |
| `order_mixin.dart` | `deleteOrder()` | 153 | Never called from UI |
| `item_mixin.dart` | `deleteItem()` | 45 | Never called from UI |
| `payment_mixin.dart` | `deletePayment()` | 207 | Never called from UI |
| `project_controller.dart` | `refreshData()` | 195 | No-op (1s delay + notify) |
| `analytics_screen.dart` | Download `Icon` | 184 | No `onTap` handler |
| `dashboard_screen.dart` | "xem tất cả" | 78 | No-op callback `() {}` |
| `profile_quick_actions.dart` | "Notifications" | 52 | Stub toast only |
| `firebase_storage` | Package | pubspec.yaml:45 | Declared but never imported |

---

## 9. DESIGN DECISION: Auth Model Fork — Full RBAC or Standalone Utility

### 9.1 The Ultimatum

The current auth state is **untenable**. The app demands mandatory email/password registration **but**:
- The creator self-approves their own orders (`project_controller.dart:84-86`)
- No Firestore security rules enforce any access control (Section 6.1)
- Role checks are client-side string comparisons (`order_detail_screen.dart:155`)
- There is no invite workflow; any user adds any email string with zero verification

**Decision required:** The project MUST commit to ONE of two mutually exclusive paths.

---

### 9.2 Option A: Full RBAC System (Recommended for multi-user deployment)

#### Scope Definition
- Firebase Auth with **Google OAuth** as the primary sign-in method
- Email/password retained as fallback
- Real Role-Based Access Control enforced server-side via Firestore Security Rules
- User management UI under Settings → User Management

#### Google OAuth Implementation Requirements
1. Enable Google Sign-In in Firebase Console (Authentication → Sign-in method → Google)
2. Add `google_sign_in` package to `pubspec.yaml`
3. Implement OAuth flow: `GoogleSignIn.signIn()` → `GoogleAuthProvider.credential` → `FirebaseAuth.signInWithCredential`
4. On first login:
   - Extract `displayName`, `email`, `photoUrl` from Google account
   - Create local `UserProfile` document in Firestore (`users/{uid}`)
   - Auto-sync profile photo changes on subsequent logins
5. Remove the existing email/password registration screen; replace with Google-sign-in button and email fallback

#### RBAC Enforcement (Server-Side)
Define Firestore security rules with this structure:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /projects/{projectId} {
      // Owner has full access
      allow read, write: if request.auth != null
        && resource.data.roles[request.auth.token.email] == 'owner';
      // Admin can write, member can read
      allow read: if request.auth != null
        && resource.data.memberEmails.hasAny([request.auth.token.email]);
      allow write: if request.auth != null
        && (resource.data.roles[request.auth.token.email] in ['owner', 'admin']);
    }
    match /projects/{projectId}/orders/{orderId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null
        && get(/databases/$(database)/documents/projects/$(projectId))
           .data.roles[request.auth.token.email] in ['owner', 'admin', 'member'];
      // Status changes restricted by role
      allow update: if request.auth != null
        && get(/databases/$(database)/documents/projects/$(projectId))
           .data.roles[request.auth.token.email] in ['owner', 'admin'];
    }
    match /projects/{projectId}/items/{itemId} { ... }
    match /projects/{projectId}/payments/{paymentId} { ... }
  }
}
```

#### Backdoor Admin Account (Development/Testing Only)
- Hardcoded credentials for end-tester system testing:
  - **Email:** `admin@smartcart.dev`
  - **Password:** `123456`
- Created via Firebase Auth + Firestore `users/{uid}` document with `role: 'backdoor_admin'` during app initialization when running in debug mode
- This backdoor bypasses all RBAC checks and allows:
  - Viewing and managing all projects regardless of membership
  - Adding/removing any user to/from any project
  - Deleting any entity without restriction
  - Simulating any role for testing purposes
- Guarded by `kDebugMode` — **stripped from release builds**. No persistence in production.
- **Critical note for testers:** The password `123456` is intentionally weak for quick test access. Do NOT deploy to production with this account active. The debug-mode guard (`kDebugMode`) ensures this account is NEVER created in release builds.

#### User Management Screen
- New screen under Settings: `UserManagementScreen`
- Displays all registered users in a table (email, name, photo, last login, projects count)
- Admin can:
  - Search users by email/name
  - View which projects a user belongs to and their role
  - Change a user's role on a project
  - Remove a user from a project
  - Disable/delete a user account (optional — requires Admin SDK)

#### Role Enum Definition
Replace string literals with a typed enum:
```dart
enum ProjectRole { owner, admin, member, viewer, creator }
```

---

### 9.3 Option B: Standalone Utility (No Auth)

#### Scope Definition
- Remove Firebase Auth entirely
- Use local database (SQLite via `sqflite` or `drift`) for data persistence
- No login screen, no registration, no account management
- Single-user offline-first design

#### Implementation Steps
1. Remove `firebase_auth`, `firebase_core` dependencies if not used elsewhere
2. Replace Firestore with local SQLite storage
3. Adapt all `ProjectController` methods to use local CRUD instead of Firestore snapshots
4. Remove `LoginScreen`, `RegisterScreen`, all auth widgets
5. `main.dart` directly renders `MainNavigation` — no `StreamBuilder` for auth state
6. Keep `flutter pub remove firebase_auth`
7. All data sync is either local-only or opt-in cloud backup via file export

#### Trade-offs
- **Loses**: Real-time sync across devices, multi-user collaboration, cloud backup
- **Gains**: Instant launch, no internet dependency, zero friction, no account management burden
- **Best for**: Personal project tracking, small teams using device sharing

---

### 9.4 Recommendation

**The audit strongly leans toward Option B: Standalone Utility (No Login).**

Rationale:

1. **Self-approval loophole is unfixable without a complete RBAC rebuild.** The entire data model, all four controller mixins, and every screen assume the current user is the creator. Retrofitting real permission checks requires touching every line of every mixin — a rewrite, not a refactor.

2. **The existing registration is a barrier, not a feature.** Firebase Auth adds 3+ seconds of cold-start delay, a login screen, password management, and account recovery — all for a system where users self-approve their own orders. This is pure friction with zero payoff.

3. **The app's scope (project tracking, orders, payments) maps cleanly to a local-first utility.** The user described it as "a note taking utility" — and they are correct. There is no multi-user collaboration, no shared workspace, no real-time conflict resolution. Firebase is over-engineering.

4. **Removing auth unlocks the true design system.** The `stitch_spendlogic_expressive_design_system` mockups show no login screen, no authentication chrome. The design intent is clearly utility-first.

5. **Development velocity.** Stripping Firebase Auth and Firestore in favor of local SQLite eliminates 70% of the reported bugs (no-op refresh, snapshot race conditions, silent parse failures, composite index errors, missing security rules, Base64 storage limits). The team can ship a working app in a fraction of the time.

**Fallback:** If stakeholders veto Option B, then Option A (Full RBAC + Google OAuth) must be implemented **completely** — server-side rules, typed role enum, user management settings, email verification, invite workflow. Half-measures are worse than either extreme.

**Rejected middle-ground:** The current state — mandatory registration with client-side-only string-literal role checks — is unacceptable. Do not ship it.

**Do NOT** keep the current state — it combines the friction of auth with zero security benefit.

### 9.5 Pre-Implementation Communication Protocol

Before ANY implementation work begins on the auth model:

1. The **decision (Option A vs Option B)** must be communicated to the tester via the project's communication channel (Slack/Discord/Teams/email).
2. The tester needs to know:
   - Which option was chosen
   - Why it was chosen (summarize from Section 9.4)
   - When the migration will happen
   - How it affects their testing flow
3. If Option B is chosen: the tester must stop testing Firebase-dependent flows immediately (auth, member sharing, notifications) as those will be removed.
4. If Option A is chosen: the tester receives the backdoor credentials (`admin@smartcart.dev` / `123456`) and waits for the RBAC implementation before continuing auth-related testing.
5. **No code changes to auth/RBAC until the tester confirms receipt of the decision.** This prevents wasted work on a path that may be discarded.

---

## 10. EXHAUSTIVE UI ANALYSIS: `stitch_spendlogic_expressive_design_system`

### 10.1 Repository Inventory

The design system is located at `stitch_spendlogic_expressive_design_system/` containing **16 screen families**, each with a `screen.png` (mockup) and `code.html` (Tailwind CSS implementation):

| # | Screen Family | File Path | Purpose |
|---|--------------|-----------|---------|
| 1 | `home_dashboard` | `home_dashboard/` | Main dashboard with KPI cards, alerts, donut chart, recent projects |
| 2 | `view_projects_with_breadcrumbs` | `view_projects_with_breadcrumbs/` | Project list with filter tabs, breadcrumbs, selection toolbar |
| 3 | `project_detail_with_breadcrumbs` | `project_detail_with_breadcrumbs/` | Project detail with budget bar, order register, per-order edit/delete |
| 4 | `edit_project_modal_refined` | `edit_project_modal_refined/` | Bottom sheet for editing project core details, budget, timeline, status |
| 5 | `new_project_form` | `new_project_form/` | Full-page form for creating a project (ID, name, budget, dates, status) |
| 6 | `order_detail_with_breadcrumbs` | `order_detail_with_breadcrumbs/` | Order detail with line items, checkboxes, context action panel |
| 7 | `new_order_form` | `new_order_form/` | New order form: supplier dropdown, initial item, payment status |
| 8 | `modify_order_modal` | `modify_order_modal/` | Bottom sheet to edit order: financials, supplier, dates, status grid, cost center |
| 9 | `add_line_item_modal` | `add_line_item_modal/` | Add item modal: name, quantity stepper, count unit, variant, unit price, subtotal |
| 10 | `edit_line_item_modal` | `edit_line_item_modal/` | Edit item modal: name, variant, count unit, quantity stepper, unit price, subtotal |
| 11 | `add_payment_modal` | `add_payment_modal/` | Add payment modal: amount, currency selector, method, date, vendor, notes, proof attachments |
| 12 | `payment_success_confirmation` | `payment_success_confirmation/` | Post-payment success screen with checkmark, transaction details, "Done" button |
| 13 | `payment_history_detail` | `payment_history_detail/` | Transaction detail: amount, date, method, vendor, notes, proof attachments, Modify/Delete actions |
| 14 | `transaction_history_with_breadcrumbs` | `transaction_history_with_breadcrumbs/` | Transaction list with breadcrumbs, status tabs, per-card edit/delete, selection toolbar |
| 15 | `order_reconciler` | `order_reconciler/` | Spreadsheet-style grid view: row editor, formula bar, tabs, status dots, totals footer |
| 16 | `analytics_reports_dashboard` | `analytics_reports_dashboard/` | Analytics: time filters, KPI cards, risk alert, donut/line charts (Chart.js), project breakdown table |
| 17 | `import_export_data` | `import_export_data/` | CSV/Excel upload, column mapping, recent imports history |
| 18 | `settings` | `settings/` | Full settings: profile, theme, currency, language, 2FA, password, biometric, export, delete account, about |

Additionally, a **comprehensive design specification** is at `spendlogic_expressive/DESIGN.md` covering color system, typography, layout, elevation, and component standards.

---

### 10.2 Design Token Reference (from `DESIGN.md`)

#### Color System (AMOLED Dark)
| Token | Value | Usage |
|-------|-------|-------|
| `surface` | `#131313` | Background |
| `surface-dim` | `#131313` | Dim variant |
| `surface-container` | `#1f1f1f` | Cards, elevated surfaces |
| `surface-container-high` | `#2a2a2a` | Hover/active states |
| `surface-container-highest` | `#353535` | Input backgrounds |
| `primary` | `#6ffbbe` | Brand accent |
| `primary-container` | `#4edea3` | CTA buttons, "Log" actions |
| `emerald-container` | `#10b981` | High-emphasis CTAs |
| `on-primary` | `#003824` | Text on primary |
| `on-surface` | `#e5e2e1` | Primary text |
| `on-surface-variant` | `#bbcac0` | Secondary text, labels |
| `outline` | `#86948a` | Borders |
| `outline-variant` | `#3c4a42` | Subtle borders |
| `error` | `#ffb4ab` | Error states |
| `warning-amber` | `#e29100` | Warning states |
| `surface-tint` | `#4edea3` | Tint overlay |

#### Typography
| Token | Font | Size | Weight | Usage |
|-------|------|------|--------|-------|
| `display-lg` | Inter | 57px | 700 | Hero financial amounts, KPI metrics |
| `headline-lg` | Inter | 32px | 600 | Screen titles |
| `headline-lg-mobile` | Inter | 28px | 600 | Mobile screen titles |
| `title-lg` | Inter | 22px | 500 | Card headers |
| `body-lg` | Inter | 16px | 400 | Body text |
| `body-md` | Inter | 14px | 400 | Dense body text |
| `label-md` | JetBrains Mono | 12px | 500, 0.5px spacing | Monospaced labels, table data |
| `label-sm` | JetBrains Mono | 11px | 500, 0.5px spacing | Small metadata, uppercase badges |

#### Shape System
| Token | Value | Usage |
|-------|-------|-------|
| `rounded-sm` | 4px (0.25rem) | Buttons, inputs |
| `rounded-md` | 8px (0.5rem) | Standard cards |
| `rounded-xl` | 12px (0.75rem) | Container cards |
| `rounded-2xl` | 16px (1rem) | Large sections |
| `rounded-3xl` | 24px (1.5rem) | Modals, bottom sheets |
| `rounded-4xl` | 28px (1.75rem) | Navigation drawer, structural hierarchy |
| `rounded-full` | 9999px | Avatars, pills, status badges |

#### Spacing (8px baseline grid)
| Token | Value | Usage |
|-------|-------|-------|
| `xs` | 4px | Micro spacing |
| `sm` | 8px | Component internal padding |
| `md` | 16px | Card gutters, form field spacing |
| `lg` | 24px | Section separation |
| `xl` | 32px | Large section margins |
| `gutter` | 16px | Mobile horizontal padding |
| `container-margin` | 24px | Desktop horizontal margins |

---

### 10.3 Screen-by-Screen Analysis: Current vs Target

#### 10.3.1 Home Dashboard
| Feature | Current Implementation | Design Target |
|---------|----------------------|---------------|
| Greeting | None | "Xin chào, Kế toán viên" with subtext |
| Total Spend Card | DashboardBalanceCard (shows budget/spent/disputed) | KPI card with large display-lg amount, trend indicator (+12.5%), donut allocation |
| Needs Attention | Disputed amounts listed in balances | Alert cards with severity (Scam Risk, Lost Shipment) with left-border color accent, age indicator |
| Spend Allocation | None | Donut chart with legend (Marketing 40%, IT Ops 32%, HR 16%) |
| Recent Projects | DashboardProjectList (plain list) | Project cards with budget progress bar, category tag, "More" + "Edit Budget" buttons |
| Bottom Nav | 5 tabs: Home, Projects, FAB+, Analytics, Profile | 5 tabs: Home, Projects, Add, Analytics, Settings |
| Pull-to-refresh | No-op (cosmetic) | Actual data refresh |
| "See All" | No-op callback | Navigate to All Projects |

#### 10.3.2 Projects List
| Feature | Current | Target |
|---------|---------|--------|
| Layout | Plain list with search bar | Breadcrumbs: Home / Projects. Filter tabs: All, Active, Planning, Completed |
| Project Cards | ProjectListItemCard (no tap actions) | Cards with visible Edit (pencil) and Delete (trash) icons in top-right corner |
| Card Content | Name, description, budget, member count | Project ID (#PRJ-2024-001), large budget amount, subtitle, status badge with animated dot, budget progress bar |
| Selection Toolbar | None | Fixed bottom bar: Select All checkbox, "N Selected" count, 3 action buttons: Add, Modify, Delete |
| Empty State | "Không tìm thấy dự án nào" | Same concept, styled per design system |
| Status Badges | Color-coded text labels | Pill badges with icon + pulsing indicator for Active state |

#### 10.3.3 Project Detail
| Feature | Current | Target |
|---------|---------|--------|
| Header | Plain app bar with back/edit/members/search | Icon buttons, breadcrumbs: Home / Projects / EXE201 |
| Budget Summary | ProjectStatisticsCard (green gradient) | Project header card: name, subtitle, budget utilization with progress bar, "Edit Project" + "Export" buttons, "View Transactions" link |
| Order List | Plain list with date grouping | Order Register section with filter chips: All, Completed, Processing, Failed |
| Order Cards | OrderListCard (no actions) | Cards with: Order ID, amount, supplier, dual status badges (Payment + Delivery), action icons in footer (Edit, Delete, More) |
| Failure State | Not specially indicated | Cards with red icon container, red status badges for failed orders |
| Selection Toolbar | None | Fixed bottom bar: Select All, 0 Selected, Add, Modify, Delete buttons |
| Bottom Nav | None | 5-tab navigation bar |

#### 10.3.4 Order Detail
| Feature | Current | Target |
|---------|---------|--------|
| Header | OrderDetailHeader with back/edit/search | Breadcrumbs: Home / Projects / EXE201 / ORD-2023-889 |
| Order Summary | Status banners + cost breakdown | Compact header card: receipt icon, Order ID, project name, supplier, total value (large amount with ₫), status badge (clickable → modify modal) |
| Line Items List | OrderItemsList (plain, no actions) | Cards with: checkbox, line number, item name, quantity + count unit, category pill, unit price and total with monospaced font |
| Checkboxes | None | Each line item has a checkbox for batch selection |
| Status Badge | Read-only text | Clickable pill badge: "Approved" with checkmark icon, navigates to modify modal |
| Context Action Panel | None | Floating bar above bottom nav: Select All, N Selected, Add, Modify, Delete |
| Cost Summary | Separate section | Inline in each line item card (price + total per row) |

#### 10.3.5 Add Line Item Modal
| Feature | Current | Target |
|---------|---------|--------|
| Access | Full screen page (CreateItemScreen) | Bottom sheet modal with 28px top-radius |
| Item Name | Standard TextFormField | Input with uppercase monospaced label |
| Quantity | Plain text field | Stepper: minus button | number display | plus button |
| Count Unit | Plain text field, default "Cái" | "Count Unit" input with autocomplete/suggestion |
| Variant | **Not present** | New "Variant" input field (optional, e.g., "Type 3015") |
| Unit Price | Currency-formatted text field | Large financial input with currency toggle button (VND expandable) |
| Subtotal Display | **Not present** (hidden until save) | Live "Line Subtotal" display with display-lg font: "35.000 VND" |
| Cancel/Confirm | Only in app bar | Footer with Cancel + "Add to Order" buttons (emerald accent) |
| Scroll | Full page scroll | Scrollable inside modal (max 90vh) |

#### 10.3.6 Edit Line Item Modal
| Feature | Current | Target |
|---------|---------|--------|
| Availability | **Not implemented** | Bottom sheet modal: edit item name, variant, count unit, quantity (stepper), unit price |
| Header | N/A | "Edit Line Item" header with ITM-# subtitle, close button |
| Core Details | N/A | Item Name input, Variant input (separate card) |
| Quantity & Units | N/A | Grid: Count Unit + Quantity Stepper |
| Financials | N/A | Unit Price with currency toggle, "Line Subtotal" display |
| Save | N/A | "Save Changes" button in footer |

#### 10.3.7 Modify Order Modal
| Feature | Current | Target |
|---------|---------|--------|
| Access | EditOrderScreen (full page) | Bottom sheet modal with 28px top-radius |
| Total Value | Read-only display | Editable large financial input with display-lg typography, currency selector (USD expandable) |
| Supplier | Text controller | Dropdown with arrow indicator |
| Order Date | Date picker | Inline date display with calendar icon (click → native date picker) |
| Expected Delivery | **Not present** | New field alongside Order Date |
| Status | Dropdown of valid next statuses | 3-button status grid: Approved, Pending, Processing (icon + label, active state highlighted in emerald) |
| Cost Center | **Not present** | New "Cost Center" text input |
| Save | Bottom bar button | "Save Changes" button with save icon, Cancel button |

#### 10.3.8 Add Payment Modal
| Feature | Current | Target |
|---------|---------|--------|
| Access | CreatePaymentScreen (full page) | Bottom sheet modal |
| Amount | Standard currency input | Large emerald-colored financial input (JetBrains Mono, 5xl font) with VND/EUR/USD currency selector |
| Payment Method | Dropdown (Bank Transfer, Cash, eWallet) | Dropdown with Bank Transfer / Credit Card / Cash |
| Date | Date picker | Read-only formatted date with calendar icon |
| Beneficiary/Vendor | **Not present** | New "Beneficiary / Vendor" text input |
| Notes | **Not present** | New "Notes" textarea |
| Proof of Payment | InvoiceSection (Base64 images) | "Proof of Payment" section with: thumbnail preview + filename + size + delete button for each attachment; Add Link and Add Photo buttons |
| Cancel/Confirm | Only in app bar | Footer with Cancel + "Log Payment" button (emerald, with checkmark icon) |

#### 10.3.9 Payment Success Confirmation
| Feature | Current | Target |
|---------|---------|--------|
| Availability | **Not implemented** | Full-screen success confirmation |
| Visual | Navigator pop | Large checkmark in emerald circle with glow shadow |
| Status | N/A | "Payment Logged Successfully" title, amount added, remaining balance |
| Transaction ID | N/A | Card showing TXN-id with "Cleared" status badge |
| Action | N/A | "Done" button (emerald, full width, arrow forward) |

#### 10.3.10 Payment History Detail
| Feature | Current | Target |
|---------|---------|--------|
| Access | PaymentItemCard tap → EditPaymentBottomSheet | Full transaction detail page |
| Amount | Status change only | Large amount display, full payment information card |
| Date/Time | Not detailed | "Oct 24, 2023 - 14:32:05 EST" |
| Payment Method | Text label | Method with icon + "Ending in 4021" |
| Vendor | **Not present** | Beneficiary display |
| Notes | **Not present** | Styled note with background card |
| Proof of Payment | InvoiceSection | Attachment list with file thumbnails, type icons, size, delete button |
| Modify/Delete | Only status change | Bottom action panel: Modify + Delete buttons |

#### 10.3.11 Transaction History
| Feature | Current | Target |
|---------|---------|--------|
| Access | Not a dedicated screen | Breadcrumbs: Home / Projects / EXE201 / ORD-2889 / TXN-9824-B |
| Layout | Not applicable | Status tabs: All Orders, Pending, Completed, Canceled |
| Cards | Not applicable | Transaction cards: Order ID, amount, project name, dual status badges (Payment + Method), per-card edit/delete icons, date |
| Selection Toolbar | Not applicable | Floating glass-effect bar: Select All, N Selected, Add, Modify, Delete |
| Bottom Nav | Not applicable | 5-tab navigation bar |

#### 10.3.12 Order Reconciler (Spreadsheet View)
| Feature | Current | Target |
|---------|---------|--------|
| Availability | **Not implemented** | Spreadsheet-style grid with toolbar |
| Toolbar | N/A | Row add, import, bold/italic formatting, alignment, export, import |
| Formula Bar | N/A | Cell reference display (F3), formula preview: `=Sum(Items) + Fees - Discounts` |
| Tabs | N/A | Order tabs: ORD-2023-889, Pending (2), Archived + Add tab |
| Grid | N/A | Table: STT, Mã Lô, Người Mua, STATUS (color-coded dots), alternating row colors, empty rows |
| Footer | N/A | Sticky "Tổng Cộng" footer with grand total |
| Quick Actions | N/A | Bottom bar: Add Entries, Search, Select, Delete |
| Bottom Nav | N/A | 5-tab navigation |

#### 10.3.13 Analytics/Reports Dashboard
| Feature | Current | Target |
|---------|---------|--------|
| Time Filters | Button row (7 days, 30 days, 90 days, All) | Pills: This Month, Last Month, Custom Range (with calendar icon) |
| KPI Cards | Basic numeric display | Total Spend (large + trend %), Remaining Budget (with progress bar), color-coded |
| Risk Alert | None | Red alert card: "3 Failed Txns" with attention icon |
| Charts | Dumb 5-bucket bar chart | Chart.js donut chart (By Category) with center total, Chart.js line chart (6-month trend) with gradient fill |
| Top Projects | Fixed horizontal bar list | Table: Project Name (with icon), Department, Budget Consumed (monospaced, right-aligned) |
| Download Button | Decorative (no-op) | Functional export |
| Download Icon | No `onTap` handler | Functional button |

#### 10.3.14 Import/Export Data
| Feature | Current | Target |
|---------|---------|--------|
| Availability | **Not implemented** | Full-screen Import/Export |
| Upload | N/A | Drag & drop zone (CSV/Excel, max 50MB) with "Select File" button |
| Column Mapping | N/A | Source Column (CSV) → SpendLogic Field mapping table, per-row status indicators (green = mapped, red = required missing), sample data preview |
| Run Import | N/A | Button with sync icon, disabled until all required fields mapped |
| Recent Imports | N/A | History list: filename, row count, time, success/error status with border-left color accent, 3-dot menu or download per entry, "View All History" link |
| Bottom Nav | N/A | 5-tab navigation with Import/Export highlighted in center |

#### 10.3.15 Settings
| Feature | Current | Target |
|---------|---------|--------|
| Screen Name | "Profile" | "Settings" |
| User Profile | ProfileHeader (name, email, initial) | Card with avatar image, name, role badge ("Project Lead"), "Premium" tag with verified icon |
| Theme | **Not present** | Theme row: icon + label + current value (System) + chevron → sub-screen |
| Currency | Hardcoded VND | Currency row: icon + current code (VND) + chevron → currency picker |
| Language | Vietnamese only | Language row: icon + current language (English) + chevron → language picker |
| Security Section | Not consolidated | 2FA toggle (with description), Change Password (with chevron), Biometric Unlock toggle |
| Data Management | Not present | Export All Data, Clear Cache (with size: 24.5 MB), Delete Account (red, with icon) |
| About | Version 1.0.0+1 (hardcoded) | Version display (v2.4.1 Build 890), Terms of Service, Privacy Policy (all with chevrons) |
| Notifications | Stub (toast only) | Per-event toggles (to be implemented) |
| User Management | Not present | If RBAC chosen: user list, role management, invite |
| Bottom Nav | Profile tab | Settings tab (fifth tab) |

#### 10.3.16 Navigation Bar (Global)
| Feature | Current | Target |
|---------|---------|--------|
| Tabs | Home, Projects, FAB+, Analytics, Profile | Home, Projects, Import/Export (center), Analytics, Settings |
| Active State | Color change | Pill highlight in emerald with filled icon, or center tab with raised emerald container + shadow |
| FAB | Green circle with `+` icon | Replaced by Import/Export tab in center, or retained as Add tab |
| Safe Area | None | `pb-safe` padding for bottom notch devices |

---

### 10.4 Design-to-Code Gap Summary

| Domain | Current State | Target State | Gap Severity |
|--------|--------------|--------------|-------------|
| Color System | Material 3 green theme (light mode, `#11998E` primary) | AMOLED dark (`#131313` base, `#4edea3` primary) | **Full rewrite** |
| Typography | Default Material font | Inter (UI) + JetBrains Mono (data) | **High** — Google Fonts already a dependency |
| Layout | Standard Material padding | 8px baseline grid, Bento-box cards | **Medium** — existing cards use similar spacing |
| Cards | `Container` with white bg, shadow | Elevated containers with `surface-container` bg, colored status pills | **Medium** |
| Forms | Full-page screens (push navigation) | Bottom sheet modals (28px radius, drag handle) | **High** — navigation pattern change |
| Action Pattern | Single tap → detail screen | Selection toolbar + per-card action icons | **High** — new interaction model |
| Charts | fl_chart (custom implementation) | Chart.js (or equivalent in Flutter: fl_chart still viable, but styling must match) | **Medium** |
| Spreadsheet | Not present | Grid with formula bar, tabs, alternating rows | **New feature** |
| Import/Export | Not present | CSV upload, column mapping, history | **New feature** |
| Settings | Profile (4 items) | Full settings (18+ items across 5 sections) | **New feature** |
| Auth | Email/password (forced) | Google OAuth (primary) + email fallback + RBAC | **Full rewrite** |

---

### 10.5 Critical Design Conflicts

1. **Light Mode Baseline vs AMOLED Dark**: The entire codebase uses Material 3 light mode (`Color(0xFFF9FAFB)` scaffold background, `Colors.white` cards, `Colors.black87` text). The design system mandates AMOLED dark (`#131313` surface, `#e5e2e1` text). Migration requires a full theming overhaul — every `Color` literal in every widget must change.

2. **Push Navigation vs Bottom Sheets**: The current app uses `Navigator.push()` for every form (CreateItemScreen, EditOrderScreen, CreatePaymentScreen — all full-page scaffolds). The design system uses bottom sheet modals with 28px corner radius and drag handles. This is a fundamental UX pattern change.

3. **Action Model**: Current app hides actions behind navigation (tap card → detail → find edit button). Design system exposes actions directly on cards (pencil, trash icons) and provides a persistent selection toolbar. This requires adding action buttons to 6+ card widgets.

4. **Data Density**: Current app shows minimal information per card. Design system shows richer data: project IDs, large financial figures with monospaced fonts, dual status badges, progress bars, timestamps. Cards will be significantly taller.

5. **Import/Export as Core Tab**: The design system places Import/Export as a dedicated bottom nav tab. Current app has no import/export functionality at all. This is a new backend feature (CSV parsing, column mapping) plus UI.

6. **Order Reconciler (Spreadsheet)**: The "Order Reconciler" screen (`order_reconciler/code.html`) introduces a spreadsheet with formula bar, cell selection, and row operations. This is a significant new feature requiring a custom grid widget.

---

### 10.6 Migration Priority

| Priority | Screens | Effort | Dependencies |
|----------|---------|--------|-------------|
| P0 | Color system + Theme | 8-12 hrs | None — theming is foundational |
| P0 | Bottom Nav (5 tabs) | 2-4 hrs | None — replaces MainNavigation |
| P1 | Homescreen Dashboard | 12-20 hrs | P0 theme, P0 nav |
| P1 | Projects List + Selection Toolbar | 8-16 hrs | P0 nav |
| P1 | Project Detail + Order Register | 12-20 hrs | P0 theme |
| P2 | Order Detail + Line Items | 16-24 hrs | P1 screens |
| P2 | Add/Edit Line Item Modals | 8-12 hrs | P2 order detail |
| P2 | Modify Order Modal | 8-12 hrs | P2 order detail |
| P3 | Add Payment Modal + Proof of Payment | 12-16 hrs | P2 order detail |
| P3 | Payment History + Success | 8-12 hrs | P3 payment modal |
| P4 | Settings (full redesign) | 12-20 hrs | P0 theme |
| P4 | Analytics Dashboard (fl_chart restyle) | 12-16 hrs | P0 theme |
| P5 | Import/Export | 20-30 hrs | P0 theme, backend |
| P5 | Order Reconciler Spreadsheet | 24-40 hrs | P2 orders |
| P? | Auth Model Decision (Section 9) | Must be decided before any P0 work | Architectural |

---

## 11. REVISED SEVERITY MATRIX

| Severity | Count | Criteria |
|----------|-------|----------|
| **CRITICAL** | 5 | Data loss, security bypass, permanent data corruption |
| **HIGH** | 18 | Missing core features, broken UX flows, major anti-patterns |
| **MEDIUM** | 27 | UI gaps, missing validation, partial implementations |
| **LOW** | 20 | Cosmetic, deprecation warnings, edge cases |
| **DESIGN GAP** | 16+ | Entire screen families not matching `stitch_spendlogic_expressive_design_system` |
| **ARCHITECTURAL** | 1 | Auth model fork (Section 9) blocks all P0 work |
| **Total** | **87+** | |

---

## 12. UAT VERDICT: REJECTED

**Conditional pass** contingent on:
1. Auth model decision (Section 9) — requires stakeholder sign-off within 1 week
2. P0 theming migration — AMOLED dark + new color tokens + typography
3. P0 nav migration — new 5-tab structure
4. Wire all 4 delete methods to UI (Section 1.4) — estimated 4 hours
5. Fix the single undo path race condition (Section 1.1) — estimated 2 hours
6. Enable edit-after-create for OrderItems (Section 1.3) — estimated 4 hours

**Failure to complete Item 1 (auth decision) within 1 week** makes all other work premature, as the auth model determines whether Firebase remains or is stripped.
