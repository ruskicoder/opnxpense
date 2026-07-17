# UAT Audit Report — Round 6

**Project:** SmartCart  
**Audit Date:** 2026-07-08  
**Auditor:** End-user / Product Owner  
**Platform:** Android (Flutter — local SQLite)  
**Reference Design System:** `stitch_spendlogic_expressive_design_system/`  
**Verdict: PARTIALLY ACCEPTABLE — Round 5 fixes are mostly implemented, but critical UI elements, navigation breadcrumbs, and edit-form parity are missing**

---

## Executive Summary

The development team has made excellent progress in implementing the SQLite settings hooks, AMOLED theme support, custom currency fields, JSON-only import/export flow, group-level expense sub-panels, inline status dropdowns, and group creation constraints. 

However, UAT fails on a few outstanding issues:
1. **Missing Breadcrumbs**: The `Breadcrumb` navigation widget was not created or integrated into `OrderDetailScreen`.
2. **Missing Card Variant Badge**: The newly added `variant` field in `OrderItem` is not rendered anywhere on the `OrderItemCard`.
3. **Edit Item Screen Gaps**: The form upgrades (stepper, unit autocomplete, new unit save warning, live subtotal panel) were implemented in `CreateItemScreen` but entirely omitted in `EditItemScreen`.
4. **Create Payment Screen Default Status**: The starting payment status still defaults to `completed` in code instead of `notStarted`.

This document lists the verification status of Round 5 requirements and provides the **exact code snippets and file modifications** required for Round 6.

---

## ROUND 5 VERIFICATION STATUS

| Ref | Round 5 Requirement | Status | Verification Detail |
|---|---|---|---|
| 1 | **Group Expense Sub-Panel** | **PASSED** | Displays group-level `addExpenses` and `subExpenses` above the group total row inside group cards. |
| 2 | **Group Edit Button** | **PASSED** | Edit button is added to the group header and correctly triggers the group edit modal. |
| 3 | **Ungroup & Move Actions** | **PASSED** | Multi-select toolbar includes "Hủy gộp" (Ungroup) and "Di chuyển" (Move) buttons with dynamic context-gating. |
| 4 | **Item-to-Group Mapping Constraints** | **PASSED** | Items are successfully removed from old groups when moved or grouped elsewhere. Empty groups are pruned immediately. |
| 5 | **Subtotal Calculations Formatting** | **PASSED** | Ungrouped items, group subtotals, order subtotal, and order expenses are correctly structured. Negative zero `-0 đ` displays as `0 đ`. |
| 6 | **Transaction Detail Screen** | **PASSED** | Created `PaymentDetailScreen` with default read-only detail view, conditional Edit Appbar toggle, and non-completed delete restriction. |
| 7 | **New Payment Fields & Methods** | **PASSED** | Added `purchaser` and `accountNumber` fields. Extended `PaymentMethod` to include `creditCard` and `other`. |
| 8 | **Inline Status Dropdowns** | **PASSED** | Replaced payment status label on cards with quick `DropdownButton<PaymentStatus>` inline. |
| 9 | **Completed/Fail Confirmation Warnings** | **PASSED** | Dialog confirmation popups occur when changing order or payment status to `completed`, `cancelled`, or `failed`. |
| 10 | **Settings Restoration (AMOLED, Language, Currency, UoM)** | **PASSED** | settings table created, AMOLED pure black theme applied, custom currency inputs integrated, and UoM management CRUD screen completed. |
| 11 | **JSON-Only Import/Export Backup** | **PASSED** | CSV import button replaced by JSON dialog with schema check. |
| 12 | **Navigation Breadcrumbs** | **FAILED** | `Breadcrumb` widget is missing from codebase and not displayed in `OrderDetailScreen`. |
| 13 | **Variant Text Field & Silenced Category** | **PARTIAL** | Category is set to `'Chung'` silently and label is renamed to "Biến thể / Variant". However, the variant badge is **not rendered** on `OrderItemCard`. |
| 14 | **Create Item Form Upgrades** | **PARTIAL** | Quantity steppers, autocomplete, unit save prompt, and live calculations are working in `CreateItemScreen` but **completely missing** in `EditItemScreen`. |
| 15 | **Payment Screen Default Status** | **FAILED** | `CreatePaymentScreen` still defaults the initial status to `completed` in code instead of `notStarted`. |

---

## AUDIT FINDINGS: DETAILS & DEVELOPER FIXES

### 1. Navigation Breadcrumbs
The developers must create the `Breadcrumb` widget and add it below the order detail header.

#### [NEW] [breadcrumb.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/navigation/breadcrumb.dart)
Create a new file to house the breadcrumb navigation.
```dart
import 'package:flutter/material.dart';

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;

  BreadcrumbItem({required this.label, this.onTap});
}

class Breadcrumb extends StatelessWidget {
  final List<BreadcrumbItem> items;

  const Breadcrumb({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Icon(
            Icons.chevron_right,
            size: 16,
            color: isDark ? Colors.white30 : Colors.black30,
          ),
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          final isLast = index == items.length - 1;
          return GestureDetector(
            onTap: isLast ? null : item.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(
                item.label,
                style: TextStyle(
                  color: isLast 
                      ? Theme.of(context).colorScheme.primary 
                      : (isDark ? Colors.white70 : Colors.black87),
                  fontSize: 13,
                  fontWeight: isLast ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
```

#### [MODIFY] [order_detail_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/order_detail_screen.dart)
Import the breadcrumb widget and display it under the header card.
```dart
// Add import at the top of order_detail_screen.dart
import '../../widgets/navigation/breadcrumb.dart';

// Find the build method and modify the Column inside SingleChildScrollView:
@override
Widget build(BuildContext context) {
  // ...
  final project = projectController.projectsList.firstWhere(
    (p) => p.id == order.projectId,
    orElse: () => Project(name: 'Dự án', budget: 0, startDate: DateTime.now(), endDate: DateTime.now()),
  );

  return Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: SafeArea(
      child: Column(
        children: [
          OrderDetailHeader(
            order: order,
            // ... keep existing parameters ...
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // RENDER BREADCRUMB HERE
                  Breadcrumb(
                    items: [
                      BreadcrumbItem(
                        label: 'Dự án',
                        onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
                      ),
                      BreadcrumbItem(
                        label: project.name,
                        onTap: () => Navigator.pop(context),
                      ),
                      BreadcrumbItem(
                        label: order.name,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OrderStatusBanner(order: order),
                  // ... keep remaining child widgets ...
```

---

### 2. Item Variant Badge Rendering
Render the variant badge as a small chip below the item name on the item card.

#### [MODIFY] [order_item_card.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/cards/order_item_card.dart)
Update the item name layout in `OrderItemCard` to support displaying a variant chip.
```dart
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                // ADD VARIANT BADGE HERE
                if (item.variant != null && item.variant!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      item.variant!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Số lượng: ${item.quantity} ${item.unit}',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormat.currency(item.totalPrice),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
```

---

### 3. Edit Item Screen parity upgrades
Align `EditItemScreen` options with `CreateItemScreen` (quantity stepper, autocomplete, new unit dialog prompt, live calculation subtotal).

#### [MODIFY] [edit_item_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/edit_item_screen.dart)
Overwrite `edit_item_screen.dart` with the upgraded layout.
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/currency_formatter.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_config.dart';

class EditItemScreen extends StatefulWidget {
  final OrderItem item;
  final String projectId;
  
  const EditItemScreen({super.key, required this.item, required this.projectId});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _variantController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _unitController;
  double _subtotal = 0.0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _variantController = TextEditingController(text: widget.item.variant ?? '');
    _quantityController = TextEditingController(
      text: widget.item.quantity.toStringAsFixed(widget.item.quantity % 1 == 0 ? 0 : 1)
    );
    _unitPriceController = TextEditingController(
      text: CurrencyInputFormatter.formatDouble(widget.item.unitPrice)
    );
    _unitController = TextEditingController(text: widget.item.unit);
    
    _subtotal = widget.item.quantity * widget.item.unitPrice;

    _quantityController.addListener(_updateCalculations);
    _unitPriceController.addListener(_updateCalculations);
  }

  void _updateCalculations() {
    final qty = double.tryParse(_quantityController.text.trim()) ?? 0.0;
    final price = CurrencyInputFormatter.extractDouble(_unitPriceController.text.trim());
    setState(() {
      _subtotal = qty * price;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _variantController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
      filled: true,
      fillColor: Theme.of(context).dividerColor,
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      final quantity = double.tryParse(_quantityController.text.trim()) ?? 0.0;
      final unitPrice = CurrencyInputFormatter.extractDouble(_unitPriceController.text.trim());
      final unit = _unitController.text.trim();

      if (unit.isNotEmpty && !appConfig.uomList.contains(unit)) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Đơn vị đo mới'),
            content: Text('Đơn vị "$unit" chưa có trong cơ sở dữ liệu. Bạn có muốn lưu lại không?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bỏ qua')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu lại')),
            ],
          ),
        );
        if (confirm == true) {
          await appConfig.addUom(unit);
          await projectController.saveUomsToDb(appConfig.uomList);
        }
      }

      final updatedItem = widget.item.copyWith(
        name: _nameController.text.trim(),
        category: 'Chung', // silently set to Chung
        variant: _variantController.text.trim().isEmpty ? null : _variantController.text.trim(),
        quantity: quantity,
        unitPrice: unitPrice,
        unit: unit,
      );

      await projectController.updateItem(updatedItem);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Sửa Vật Tư'), backgroundColor: Colors.transparent, elevation: 0),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: _inputDecoration('Tên vật tư'),
                validator: (val) => val == null || val.isEmpty ? 'Vui lòng nhập tên vật tư' : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              double val = double.tryParse(_quantityController.text) ?? 1.0;
                              if (val > 1) {
                                _quantityController.text = (val - 1).toStringAsFixed(val % 1 == 0 ? 0 : 1);
                              }
                            },
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                labelText: 'Số lượng',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 8),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              double val = double.tryParse(_quantityController.text) ?? 0.0;
                              _quantityController.text = (val + 1).toStringAsFixed(val % 1 == 0 ? 0 : 1);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      child: Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return appConfig.uomList;
                          }
                          return appConfig.uomList.where((String option) {
                            return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (String selection) {
                          _unitController.text = selection;
                        },
                        fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                          if (textEditingController.text.isEmpty && _unitController.text.isNotEmpty) {
                            textEditingController.text = _unitController.text;
                          }
                          textEditingController.addListener(() {
                            _unitController.text = textEditingController.text;
                          });
                          return TextFormField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: const InputDecoration(
                              labelText: 'Đơn vị tính',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _variantController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: _inputDecoration('Variant / Biến thể (VD: Màu đỏ, size L...)'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitPriceController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: _inputDecoration('Đơn giá'),
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Nhập đơn giá';
                  double p = CurrencyInputFormatter.extractDouble(val);
                  if (p <= 0) return 'Giá > 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng tạm tính:', style: TextStyle(fontSize: 14)),
                    Text(
                      AppFormat.currency(_subtotal),
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Lưu Thay Đổi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### 4. Default Starting Payment Status
Fix the initial status value inside the payment creation widget.

#### [MODIFY] [create_payment_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/create_payment_screen.dart)
Initialize `_status` to `PaymentStatus.notStarted` to prevent unintentional instant locking of transactions.
```diff
<<<<
  PaymentMethod _method = PaymentMethod.bankTransfer;
  PaymentStatus _status = PaymentStatus.completed;
  DateTime _transactionDate = DateTime.now();
====
  PaymentMethod _method = PaymentMethod.bankTransfer;
  PaymentStatus _status = PaymentStatus.notStarted;
  DateTime _transactionDate = DateTime.now();
>>>>
```

---

### 5. Dialog Warning Language Alignment (Suggestion)
While not blocked since Vietnamese confirmations are rendered, we recommend aligning the Vietnamese warning prompts in `OrderDetailScreen` and `OrderPaymentHistory` to clearly include translations of "You cannot undo this action" to achieve maximum impact.
- **E.g., for OrderDetailScreen Order Status:**
  `"Bạn có chắc chắn muốn chuyển đổi đơn hàng sang trạng thái '[status]' không? Bạn không thể hoàn tác hành động này."`
- **E.g., for inline Payment Dropdowns:**
  `"Bạn có chắc chắn muốn đánh dấu giao dịch là '[status]' không? Bạn không thể hoàn tác hành động này."`
