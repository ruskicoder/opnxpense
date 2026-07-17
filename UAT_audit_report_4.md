# UAT Audit Report — Round 4

**Project:** SmartCart  
**Audit Date:** 2026-07-06  
**Auditor:** End-user / Product Owner  
**Platform:** Android (Flutter — local SQLite, no backend)  
**Reference Design System:** `stitch_spendlogic_expressive_design_system/`  
**Verdict: NOT ACCEPTABLE — Round 4 new business requirements and UX adjustments are missing or fail verification**

---

## Executive Summary

While the development team has successfully resolved the previous **40 issues from the Round 3 audit** in the `smartcart_v3.2` codebase update (restoring clean compilation, fixing payment validation crashes, implementing autocomplete, and introducing Bento settings panels), the app is now facing a new set of business logic requirements and user experience improvements for **Round 4**.

The main focus of Round 4 is to transition the order calculations from a **rigid, flat pricing structure** (static VAT, shipping, and discount inputs) to a **highly modular, formula-driven expense, discount, and grouping engine**. Additionally, we require significant UX upgrades for line items, including explicit edit/delete actions, checkboxes with Shift-Select, and custom grouping configurations.

---

## ROUND 3 VERIFICATION STATUS (v3.2 Baseline Reconciled)

All major P0 issues and features defined in the Round 3 spec have been verified as resolved in the current base:

| Ref | Round 3 Finding / Requirement | Status | Verification Detail |
|---|---|---|---|
| 1 | Payment validator fails on thousands separator | **RESOLVED** | Replaced with `CurrencyInputFormatter.extractDouble` in payment inputs. |
| 2 | ListTile background splash assertion exception | **RESOLVED** | Wrapped lists in proper `Material` widgets to support splash rendering. |
| 3 | Locked status flow gates delete operations | **RESOLVED** | Removed constraints. However, Round 4 requires verification of universal un-gated CRUD. |
| 4 | Settings panel & UoM settings manager | **RESOLVED** | Settings screen implemented with locale, theme, and CSV/JSON tools. |
| 5 | Steppers and Autocomplete in line items | **RESOLVED** | Steppers and unit Autocomplete are working on line item forms. |

---

## ROUND 4 AUDIT FINDINGS: NEW REQUIREMENT GAP ANALYSIS

### 1. Line Item UX Actions (Edit/Delete Buttons)
**Status:** **FAIL**  
- **Current Behavior:** In the order details page ([order_detail_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/order_detail_screen.dart)), line items are rendered using `OrderItemCard` ([order_item_card.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/cards/order_item_card.dart)). Users must tap the entire card to navigate to the edit screen. There are no explicit buttons indicating edit or delete options.
- **Auditor Requirement:** Add clear, dedicated action buttons (e.g., an edit pencil icon and a red trash/delete icon) directly inside the item card layout in the list. This makes the actions immediately visible and reduces clicks.

### 2. Item Model Upgrade: "Variant" Field
**Status:** **FAIL**  
- **Current Behavior:** The `OrderItem` model in [project_models.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/models/project_models.dart) has fields for `name`, `category`, `form`, `variant`, `unit`, `quantity`, `unitPrice`, `taxPercentage`, and `adjustments`. However, the variant field is not fully integrated into the creation or edit UI, and database saving rules are not updated.
- **Auditor Requirement:** Ensure `variant` (an optional text field for clarifying item details, e.g., size, color, material, or specification) is fully wired into `CreateItemScreen` and `EditItemScreen`, and properly serialized to/from JSON in SQLite database transactions.

### 3. Customizable Fees & Expenses System (Pivoting from Fixed Columns)
**Status:** **FAIL**  
- **Current Behavior:** The `Order` model in [project_models.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/models/project_models.dart) still depends on fixed fields: `vatPercent`, `shippingFee`, `discount`, and `taxPercentage` to calculate the final cost.
- **Auditor Requirement:** Pivot away from fixed calculations. Replace them with a modular list of customizable order-level and group-level expenses.
  - An order can have **no VAT**, or it can have multiple tax rates (e.g., 8% VAT on one group of items, 10% on another, and 0% on others).
  - An order can have multiple independent additional expenses (fees) and discounts.
  - Implement full CRUD operations for expenses inside the order details.
  - Group VAT configurations dynamically based on the items in the order.

### 4. Line Item Multi-Select (Checkbox, Select All, Shift-Select)
**Status:** **FAIL**  
- **Current Behavior:** Line items are display-only in the order details screen. The checkbox field inside `OrderItemCard` is partially implemented but does not support select-all triggers or advanced keyboard/mouse behaviors.
- **Auditor Requirement:**
  - Every line item card in the order details view must display a checkbox.
  - Add a "Select All" checkbox toggle at the top of the item list.
  - Implement **Shift-Select** functionality: clicking the checkbox of item A, holding Shift, and clicking the checkbox of item B should automatically select all items between A and B.

### 5. Line Item Grouping
**Status:** **FAIL**  
- **Current Behavior:** There is no concept of grouping line items in the codebase.
- **Auditor Requirement:**
  - Provide a button (e.g., "Gộp nhóm" / "Create Group") when one or more line items are selected.
  - Grouped items should be visually consolidated into a named sub-panel (group).
  - Each group must store dynamic attributes:
    - `name` (String)
    - `add_expenses` (List of additional charges applied to the group total)
    - `sub_expenses` (List of discounts/deductions applied to the group total)

### 6. Expense & Formula Engine (`add_expenses` & `sub_expenses`)
**Status:** **FAIL**  
- **Current Behavior:** No mathematical formula parsing or polarity checks exist.
- **Auditor Requirement:** 
  - Expense items must support both constant values and percentage formulas:
    - **Constant Values:** Name: "Shipping", Value: `25000`, Polarity/Operant: `+` (adds 25,000 VND to total).
    - **Formula-based Values:** Name: "VAT", Value: `total_price * 8%`, Polarity/Operant: `+` or `-` (calculates 8% of total price of the group or order it is registered in, then applies the operant).
  - **Deductions Constraint:** Subtractions/deductions must not reduce the total group or order fee to less than zero. Enforce strict type checking and validation on inputs.
  - **Default Expenses:** Every new order must be pre-populated with three default modular expenses: "VAT" (percentage), "Shipping" (constant), and "Discount" (constant). Users can edit, delete, or add new custom ones.

### 7. Universal Un-gated CRUD Regardless of Status
**Status:** **FAIL**  
- **Current Behavior:** Deletions of orders and projects are still gated by validation steps or locked states depending on status (e.g., projects can only be deleted if completed or cancelled).
- **Auditor Requirement:** The application must allow full CRUD operations (Create, Read, Update, Delete) on Projects, Orders, Line Items, and all related children entities (payments, expenses, groups) at **any status level** (including `completed`, `cancelled`, or `failed`). Warnings are allowed, but hard blocking is prohibited.

---

## SEVERITY MATRIX: ROUND 4 SPEC

| Severity | Count | Criteria |
|----------|-------|----------|
| **CRITICAL** | 3 | Formula/Deduction validation boundaries, lack of multi-selection shift-select logic, SQLite schema/JSON parsing updates for dynamic expenses and variants |
| **HIGH** | 4 | No line item checkbox actions, missing item grouping feature, lack of Edit/Delete visual buttons on line items, static pricing fields instead of modular expense CRUD |
| **MEDIUM** | 2 | Default preloaded modular expenses (VAT, Shipping, Discount), missing Variant UI input fields in line items CRUD |
| **Total** | **9** | |

---

## PROPOSED ARCHITECTURAL DESIGN (For Developers)

```mermaid
classDiagram
    class Project {
        +String id
        +String name
        +double budget
        +List~Order~ orders
    }
    class Order {
        +String id
        +String name
        +List~OrderItem~ items
        +List~ItemGroup~ groups
        +List~OrderExpense~ expenses
        +double calculateTotal()
    }
    class ItemGroup {
        +String id
        +String name
        +List~String~ itemIds
        +List~OrderExpense~ addExpenses
        +List~OrderExpense~ subExpenses
        +double calculateGroupTotal(List~OrderItem~ allItems)
    }
    class OrderItem {
        +String id
        +String name
        +String? variant
        +double quantity
        +double unitPrice
        +double getSubtotal()
    }
    class OrderExpense {
        +String id
        +String name
        +double value
        +String formula
        +String operant
        +bool isPercentage
        +double evaluate(double basePrice)
    }
    Project "1" *-- "*" Order
    Order "1" *-- "*" OrderItem
    Order "1" *-- "*" ItemGroup
    Order "1" *-- "*" OrderExpense
    ItemGroup "1" *-- "*" OrderExpense : addExpenses / subExpenses
```

---

## REQUIRED ACTIONS (Developer Checklist)

### P0 — Core Models & SQLite Mapping
1. **Extend `OrderItem` model:** Add `String? variant` parameter to constructor, JSON mapping, and `copyWith`.
2. **Implement `OrderExpense` model:**
   - Fields: `id`, `name`, `value`, `formula` (e.g. `base * 0.08`), `operant` (`+` / `-`), `isPercentage`.
   - Method: `double evaluate(double basePrice)` with validation checking that negative values don't drop the aggregate price below 0.
3. **Implement `ItemGroup` model:**
   - Fields: `id`, `name`, `itemIds` (List of item IDs belonging to group), `addExpenses` (List), `subExpenses` (List).
4. **Update `Order` model:**
   - Remove fields `vatPercent`, `shippingFee`, `discount`, `taxPercentage`.
   - Add fields `expenses` (List of `OrderExpense`) and `groups` (List of `ItemGroup`).
   - Re-write calculation properties (`totalAmount`, `vatAmount`, etc.) to sum up line items, calculate group-level costs with their respective tax/charge groups, and apply order-level modular expenses.

### P1 — User Interface & Controls (UI Folder)
5. **Update Item CRUD Screen:**
   - Add "Variant" text field to [create_item_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/create_item_screen.dart) and [edit_item_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/edit_item_screen.dart).
6. **Upgrade Item List in Order Details:**
   - Add checkboxes to every card inside [order_items_list.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/order_items_list.dart).
   - Implement "Select All" control panel.
   - Attach listener to capture shift key state on click to trigger Shift-Select range selections.
   - Add Edit/Delete icon buttons directly to [order_item_card.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/cards/order_item_card.dart) layout for immediate CRUD actions.
7. **Implement Grouping Screen/Modal:**
   - Create a popup bottom sheet to prompt for group name, addition charges, and discount expenses when items are selected.
8. **Create Expenses Management Panel:**
   - Add an inline manager screen or widget inside order details to add, edit, or remove custom fees, shipping charges, or VAT rates.

### P2 — Verification Tests
9. **Write unit tests in `test/models_and_calculations_test.dart`:**
   - Assert variant serialization/deserialization.
   - Assert formula evaluation and operant behaviors (constant vs percentage).
   - Assert that deductions cannot result in a subtotal or total value of `< 0`.
   - Assert grouping math correctness.

---

*End of report — SmartCart v1.0.0 — Round 4 UAT — 06/07/2026*
