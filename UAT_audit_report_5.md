# UAT Audit Report — Round 5

**Project:** SmartCart  
**Audit Date:** 2026-07-07  
**Auditor:** End-user / Product Owner  
**Platform:** Android (Flutter — local SQLite, no backend)  
**Reference Design System:** `stitch_spendlogic_expressive_design_system/`  
**Verdict: NOT ACCEPTABLE — Round 5 UAT requirements are missing or fail verification on critical settings, group management, and transaction screens**

---

## Executive Summary

While the development team has implemented the custom order-level expenses, checkboxes, and basic item grouping panels, the application fails user acceptance testing on crucial settings, transaction details, status change confirmations, and group editing features. 

To resolve these issues, the developers must restore the user self-made configurations from **SmartCart version 3.2** (including AMOLED support, locale toggle, autocomplete with database validation, custom currency fields, and breadcrumbs) and address the new grouping and transaction safety requirements outlined in this report.

This document contains **exact code changes and code snippets** for the required components. The developers must apply these changes directly to the codebase.

---

## ROUND 4 VERIFICATION STATUS

| Ref | Round 4 Finding / Requirement | Status | Verification Detail |
|---|---|---|---|
| 1 | Line Item UX Actions (Edit/Delete Buttons) | **PASSED** | Edit/Delete icon buttons are wired directly inside the line item cards. |
| 2 | Item Model Upgrade: "Variant" Field | **FAILED** | The field was not added to the `OrderItem` constructor/model and is missing from form screens. |
| 3 | Customizable Fees & Expenses System | **PASSED** | Custom shipping, VAT, and discounts can be dynamically created and calculated. |
| 4 | Line Item Multi-Select (Shift-Select) | **PASSED** | Multi-selection checkboxes, Select All, and Shift-Select are functioning. |
| 5 | Line Item Grouping | **PARTIAL** | Groups can be created and group subtotals calculate correctly, but no editing/management is available. |
| 6 | Expense & Formula Engine | **PASSED** | Formula-based calculations (+/- and % values) evaluate correctly. |
| 7 | Universal Un-gated CRUD | **PASSED** | Operations are allowed across all statuses (with warnings). |

---

## ROUND 5 AUDIT FINDINGS: RE-REQUISITE GAP ANALYSIS

### 1. Group Management UI & Actions
- **Group Expense Sub-Panel:** Above the "Tổng nhóm" (Group subtotal) row inside the group card, list each of the group's custom expenses (`addExpenses` and `subExpenses`) with their evaluated amount (e.g., `Phí vận chuyển: +50.000 đ` or `Giảm giá: -20.000 đ`).
- **Edit Button:** Add an edit pencil icon button next to the delete button in the group header. Tapping this opens the group editor dialog to change the group name and add/edit/delete group-level expenses.
- **Ungroup & Move Actions:** When one or more items are selected:
  - If selected items belong to any group, display a "Hủy gộp" (Ungroup/Remove from group) button. Tapping it removes the selected items from their respective groups.
  - If groups exist, display a "Chuyển nhóm" (Move to group) button. Tapping it opens a modal listing all other group names to move the selected items.

### 2. Grouping Model Constraint (Many-to-One Item Mapping)
- **Enforce Many-to-One:** An item must belong to at most one group.
- **Clean Up Groups on Move:** When an item is moved to another group (or added to a new group), it must be automatically removed from its old group. If a group becomes empty (has 0 items), delete it.
- **Context-Gate Toolbar Selection:** Apply dynamic filters on the toolbar based on selection composition.

### 3. Subtotal Display Calculations
- **Clean Subtotal Layout:** The cost summary must use the following format:
  - *Ungrouped Items Subtotal:* Sum of flat items (if any).
  - *Group Subtotal:* List each group subtotal individually with its name (e.g., `Tổng nhóm A: 1.050.000 đ`).
  - *Tổng phụ đơn hàng (Order Subtotal):* Sum of all group subtotals + sum of ungrouped items.
  - *Order Expenses:* List each order-level expense evaluated against the order subtotal.
  - *Tổng cộng (Grand Total):* Final calculated total.
- **Formatting Constraint:** Prevent negative zero values from rendering (e.g., `-0 đ` must be shown as `0 đ`).

### 4. Transaction UI & UX Handling
- **Transaction Detail Screen:** Create a dedicated screen for transaction details. Tapping a payment card in the order details screen navigates to this page.
  - *Read Mode:* Default view displaying ID, Date, Amount, Method, Status, Purchaser, Account/Card Number, and Notes.
  - *Edit Mode:* Toggleable via an "Edit" button in the AppBar. Allows editing all fields if the status is not completed.
  - *Delete Restriction:* A "Delete" button is only visible if the payment status is NOT `completed`.
- **Create Default Status:** In `CreatePaymentScreen`, default the payment status to `PaymentStatus.notStarted` instead of `completed` to prevent accidental lockouts.
- **New Fields:** Add optional `purchaser` (String) and `accountNumber` (String) fields to the `Payment` model and database.
- **Method Expansion:** Expand the `PaymentMethod` enum to include `creditCard` and `other` with proper localized UI text.
- **Status Dropdown on Order Details:** Reformat the status label on transaction cards inside `OrderDetailScreen` to be a quick `DropdownButton<PaymentStatus>`. Tapping it allows editing the status inline.
- **Completed Transition Confirmation:** Changing a payment status to `completed` must trigger a warning dialog.

### 5. High-Impact Status Confirmation Prompts
- Display a confirmation popup when changing order status or transaction status to `completed`, `cancelled`, or `failed`.
- Use the format:
  `Are you sure you want to mark this [entity] as "[status]"? You cannot undo this action/[status specific warning].`

### 6. Settings, Unit Switches, and Breadcrumbs (v3.2 Restoration)
- **Restore Settings Flow:** Re-integrate the Settings UI from version 3.2:
  - *Theme:* System, Light, Dark, AMOLED. AMOLED must apply a pure black background color (`Color(0xFF000000)`) to the scaffold.
  - *Language:* Save and apply localizations (`vi` / `en`) dynamically.
  - *Currency:* Add custom currency text fields for code (VND, USD) and symbols (đ, $) instead of a hardcoded toggle.
  - *UoM Manager:* Restore the units of measurement list CRUD manager screen.
- **Consistent Import/Export:** Import and export must both use JSON. Replace the CSV import button with a JSON import button allowing pasting a JSON string or choosing a backup file.
- **Breadcrumbs:** Import the `Breadcrumb` widget from version 3.2 and render it under the order detail header as:
  `Dự án / [Tên dự án] / [Tên đơn hàng]`.
- **Item Form Upgrades & "Variant" Correction:** On `CreateItemScreen` and `EditItemScreen`:
  - **Correction:** The developers previously mistook the meaning of "Phân loại" (Category) for "Variant". This text field must be renamed to **"Biến thể / Variant"** with **no default text placeholder** (empty by default).
  - The underlying database `category` field should be silently set to `'Chung'` for analytics, while the user's input is mapped to the `variant` field in `OrderItem`.
  - Add a stepper widget (+/- buttons) for quantity.
  - Add autocomplete suggestions for the unit field using `appConfig.uomList`.
  - If a user types a new unit, show a dialog asking if they want to save it to their saved units list.
  - Display the live subtotal (`Quantity * Unit Price`) in real-time as the user types.

---

## IMPLEMENTATION PLAN & CODE SPECIFICATIONS

Developers must apply the following code edits to implement the specified UAT features.

### Appendix A: SQLite Service Settings Extensions
Add settings storage capability to SQLite.

#### [MODIFY] [sqlite_service.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/services/sqlite_service.dart)
```dart
// Modify _initDB to create the settings table on launch
Future<Database> _initDB() async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'smartcart.db');

  return await openDatabase(
    path,
    version: 1,
    onCreate: _createDB,
    onOpen: (db) async {
      await db.execute('CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    },
  );
}

// Add these helper methods to the end of the SQLiteService class
Future<void> saveSetting(String key, String value) async {
  final db = await database;
  await db.insert(
    'settings',
    {'key': key, 'value': value},
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
}

Future<String?> getSetting(String key) async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.query(
    'settings',
    where: 'key = ?',
    whereArgs: [key],
  );
  if (maps.isEmpty) return null;
  return maps.first['value'] as String?;
}
```

---

### Appendix B: Extended Models (OrderItem, PaymentMethod, Payment)

#### [MODIFY] [project_models.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/models/project_models.dart)

Update `PaymentMethod` enum, `OrderItem` model, and `Payment` model.
```dart
enum PaymentMethod { bankTransfer, cash, eWallet, creditCard, other }

class OrderItem {
  final String id;
  final String orderId;
  String name;
  String category;
  String? form;
  String? variant; // Added variant field
  String unit;
  double quantity;
  double unitPrice;
  String? note;

  OrderItem({
    String? id,
    required this.orderId,
    required this.name,
    required this.category,
    this.form,
    this.variant,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    this.note,
  }) : id = id ?? const Uuid().v4();

  double get totalPrice => quantity * unitPrice;

  OrderItem copyWith({
    String? id,
    String? orderId,
    String? name,
    String? category,
    String? form,
    String? variant,
    String? unit,
    double? quantity,
    double? unitPrice,
    String? note,
  }) {
    return OrderItem(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      name: name ?? this.name,
      category: category ?? this.category,
      form: form ?? this.form,
      variant: variant ?? this.variant,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'name': name,
      'category': category,
      'form': form,
      'variant': variant,
      'unit': unit,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'note': note,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as String?,
      orderId: json['orderId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      form: json['form'] as String?,
      variant: json['variant'] as String?,
      unit: json['unit'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      note: json['note'] as String?,
    );
  }
}

class Payment {
  final String id;
  final String orderId;
  PaymentMethod method;
  String transactionId;
  DateTime transactionDate;
  double amount;
  PaymentStatus status;
  String? note;
  String? purchaser;      // Added optional purchaser field
  String? accountNumber;  // Added optional card/account number field

  Payment({
    String? id,
    required this.orderId,
    required this.method,
    required this.transactionId,
    required this.transactionDate,
    required this.amount,
    this.status = PaymentStatus.completed,
    this.note,
    this.purchaser,
    this.accountNumber,
  }) : id = id ?? const Uuid().v4();

  Payment copyWith({
    String? id,
    String? orderId,
    PaymentMethod? method,
    String? transactionId,
    DateTime? transactionDate,
    double? amount,
    PaymentStatus? status,
    String? note,
    String? purchaser,
    String? accountNumber,
  }) {
    return Payment(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      method: method ?? this.method,
      transactionId: transactionId ?? this.transactionId,
      transactionDate: transactionDate ?? this.transactionDate,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      note: note ?? this.note,
      purchaser: purchaser ?? this.purchaser,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'method': method.name,
      'transactionId': transactionId,
      'transactionDate': transactionDate.toIso8601String(),
      'amount': amount,
      'status': status.name,
      'note': note,
      'purchaser': purchaser,
      'accountNumber': accountNumber,
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return Payment(
      id: json['id'] as String?,
      orderId: json['orderId'] as String? ?? '',
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == json['method'],
        orElse: () => PaymentMethod.bankTransfer,
      ),
      transactionId: json['transactionId'] as String? ?? '',
      transactionDate: parseDate(json['transactionDate']),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => PaymentStatus.notStarted,
      ),
      note: json['note'] as String?,
      purchaser: json['purchaser'] as String?,
      accountNumber: json['accountNumber'] as String?,
    );
  }
}
```

Update status helpers in [status_helpers.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/utils/status_helpers.dart):
```dart
String paymentMethodToString(PaymentMethod method) {
  switch (method) {
    case PaymentMethod.bankTransfer:
      return 'Chuyển khoản';
    case PaymentMethod.cash:
      return 'Tiền mặt';
    case PaymentMethod.eWallet:
      return 'Ví điện tử';
    case PaymentMethod.creditCard:
      return 'Thẻ tín dụng';
    case PaymentMethod.other:
      return 'Khác';
  }
}
```

---

### Appendix C: ProjectController Settings and JSON Import

#### [MODIFY] [project_controller.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/controllers/project_controller.dart)
```dart
// Modify initData method to load settings from SQLite
@override
Future<void> initData() async {
  // Load configuration settings from DB if present
  final activeTheme = await db.getSetting('activeTheme') ?? 'system';
  final activeLanguage = await db.getSetting('activeLanguage') ?? 'vi';
  final currencySymbol = await db.getSetting('currencySymbol') ?? 'đ';
  final currencyCode = await db.getSetting('currencyCode') ?? 'VND';
  
  final uomsStr = await db.getSetting('unitsList');
  if (uomsStr != null) {
    try {
      final List<String> loadedUoms = List<String>.from(jsonDecode(uomsStr));
      if (loadedUoms.isNotEmpty) {
        // Apply directly to appConfig
        await appConfig.overrideUomList(loadedUoms);
      }
    } catch (_) {}
  }

  await appConfig.setTheme(activeTheme);
  await appConfig.setLanguage(activeLanguage);
  await appConfig.setCurrency(currencyCode, currencySymbol);

  // Re-read existing projects, orders, items, payments
  projectsList = await db.getProjects();
  for (var project in projectsList) {
    final String projectId = project.id;
    final orders = await db.getOrders(projectId);
    ordersMap[projectId] = orders;

    for (var order in orders) {
      final String orderId = order.id;
      final items = await db.getItems(orderId);
      if (itemsMap[projectId] == null) {
        itemsMap[projectId] = [];
      }
      itemsMap[projectId]!.removeWhere((i) => i.orderId == orderId);
      itemsMap[projectId]!.addAll(items);

      final payments = await db.getPayments(orderId);
      if (paymentsMap[projectId] == null) {
        paymentsMap[projectId] = [];
      }
      paymentsMap[projectId]!.removeWhere((p) => p.orderId == orderId);
      paymentsMap[projectId]!.addAll(payments);
    }
  }
  syncOrderPaymentStatuses();
  notifyListeners();
}

// Settings saving callbacks to hook with sqlite settings table
Future<void> saveThemeToDb(String theme) async {
  await db.saveSetting('activeTheme', theme);
}

Future<void> saveLanguageToDb(String lang) async {
  await db.saveSetting('activeLanguage', lang);
}

Future<void> saveCurrencyToDb(String code, String symbol) async {
  await db.saveSetting('currencyCode', code);
  await db.saveSetting('currencySymbol', symbol);
}

Future<void> saveUomsToDb(List<String> uoms) async {
  await db.saveSetting('unitsList', jsonEncode(uoms));
}

// Add JSON import method
Future<void> importDatabaseJson(String jsonStr) async {
  final Map<String, dynamic> decoded = jsonDecode(jsonStr);

  await db.clearAllData();

  if (decoded['projects'] is List) {
    for (var projJson in decoded['projects']) {
      final project = Project.fromJson(projJson);
      await db.saveProject(project);
    }
  }

  // Support list-based or map-based order structures
  if (decoded['orders'] is List) {
    for (var orderJson in decoded['orders']) {
      final order = Order.fromJson(orderJson);
      await db.saveOrder(order);
    }
  } else if (decoded['orders'] is Map) {
    for (var list in decoded['orders'].values) {
      if (list is List) {
        for (var orderJson in list) {
          final order = Order.fromJson(orderJson);
          await db.saveOrder(order);
        }
      }
    }
  }

  // Support list-based or map-based item structures
  if (decoded['items'] is List) {
    for (var itemJson in decoded['items']) {
      final item = OrderItem.fromJson(itemJson);
      await db.saveItem(item);
    }
  } else if (decoded['items'] is Map) {
    for (var list in decoded['items'].values) {
      if (list is List) {
        for (var itemJson in list) {
          final item = OrderItem.fromJson(itemJson);
          await db.saveItem(item);
        }
      }
    }
  }

  // Support list-based or map-based payment structures
  if (decoded['payments'] is List) {
    for (var paymentJson in decoded['payments']) {
      final payment = Payment.fromJson(paymentJson);
      await db.savePayment(payment);
    }
  } else if (decoded['payments'] is Map) {
    for (var list in decoded['payments'].values) {
      if (list is List) {
        for (var paymentJson in list) {
          final payment = Payment.fromJson(paymentJson);
          await db.savePayment(payment);
        }
      }
    }
  }

  await initData();
}
```

---

### Appendix D: Breadcrumb Navigation Widget

Create a new file: `lib/views/widgets/navigation/breadcrumb.dart`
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

---

### Appendix E: Settings and UoM Panel

#### [MODIFY] [app_config.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/services/app_config.dart)
```dart
class AppConfig extends ChangeNotifier {
  static final AppConfig _instance = AppConfig._internal();
  factory AppConfig() => _instance;
  AppConfig._internal();

  late SharedPreferences _prefs;

  String _currencyCode = 'VND';
  String _currencySymbol = 'đ';
  String _theme = 'system';
  String _language = 'vi';
  List<String> _uomList = [
    'Cái', 'Hộp', 'Kg', 'Mét', 'Lít', 'Cuộn', 'Tấm', 'Thanh', 'Bao', 'Chiếc'
  ];

  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  String get theme => _theme;
  String get language => _language;
  List<String> get uomList => _uomList;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _currencyCode = _prefs.getString('currencyCode') ?? 'VND';
    _currencySymbol = _prefs.getString('currencySymbol') ?? 'đ';
    _theme = _prefs.getString('theme') ?? 'system';
    _language = _prefs.getString('language') ?? 'vi';
    
    final storedUom = _prefs.getStringList('uomList');
    if (storedUom != null && storedUom.isNotEmpty) {
      _uomList = storedUom;
    }
    notifyListeners();
  }

  Future<void> setCurrency(String code, String symbol) async {
    _currencyCode = code;
    _currencySymbol = symbol;
    await _prefs.setString('currencyCode', code);
    await _prefs.setString('currencySymbol', symbol);
    notifyListeners();
  }

  Future<void> setTheme(String value) async {
    _theme = value;
    await _prefs.setString('theme', value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    await _prefs.setString('language', value);
    notifyListeners();
  }

  Future<void> overrideUomList(List<String> list) async {
    _uomList = list;
    await _prefs.setStringList('uomList', _uomList);
    notifyListeners();
  }

  Future<void> addUom(String uom) async {
    if (!_uomList.contains(uom)) {
      _uomList.add(uom);
      await _prefs.setStringList('uomList', _uomList);
      notifyListeners();
    }
  }

  Future<void> removeUom(String uom) async {
    if (_uomList.contains(uom)) {
      _uomList.remove(uom);
      await _prefs.setStringList('uomList', _uomList);
      notifyListeners();
    }
  }
}
```

Update formatting properties in [app_format.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/utils/app_format.dart) to be dynamic:
```dart
class AppFormat {
  static String currency(double amount) {
    final symbol = appConfig.currencySymbol;
    final code = appConfig.currencyCode;
    
    // Prevent -0.0 displaying
    final double safeAmount = amount.abs() < 0.01 ? 0.0 : amount;

    return NumberFormat.currency(
      locale: code == 'VND' ? 'vi_VN' : 'en_US', 
      symbol: symbol, 
      decimalDigits: code == 'VND' ? 0 : 2
    ).format(safeAmount);
  }

  static String compactCurrency(double amount) {
    final symbol = appConfig.currencySymbol;
    final code = appConfig.currencyCode;
    final double safeAmount = amount.abs() < 0.01 ? 0.0 : amount;

    String formattedAmount;
    if (safeAmount >= 1000000000) {
      formattedAmount = '${(safeAmount / 1000000000).toStringAsFixed(1).replaceAll('.0', '')}B';
    } else if (safeAmount >= 1000000) {
      formattedAmount = '${(safeAmount / 1000000).toStringAsFixed(1).replaceAll('.0', '')}M';
    } else if (safeAmount >= 1000) {
      formattedAmount = '${(safeAmount / 1000).toStringAsFixed(0)}K';
    } else {
      formattedAmount = safeAmount.toStringAsFixed(0);
    }

    if (code == 'USD') {
      return '$symbol$formattedAmount';
    }
    return '$formattedAmount $symbol';
  }
}
```

Update theme loading in [main.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/main.dart):
```dart
// Modify MaterialApp creation inside main.dart to dynamically bind SharedPreferences configuration values:
return MaterialApp(
  title: 'SmartCart',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.lightTheme,
  // If AMOLED theme selected, dynamically override darkTheme scaffold colors
  darkTheme: appConfig.theme == 'amoled'
      ? AppTheme.darkTheme.copyWith(
          scaffoldBackgroundColor: Colors.black,
          colorScheme: AppTheme.darkTheme.colorScheme.copyWith(
            surface: const Color(0xFF0F0F0F),
          ),
          cardTheme: AppTheme.darkTheme.cardTheme.copyWith(
            color: const Color(0xFF0F0F0F),
          ),
          bottomSheetTheme: AppTheme.darkTheme.bottomSheetTheme.copyWith(
            backgroundColor: const Color(0xFF0F0F0F),
          ),
          dialogTheme: AppTheme.darkTheme.dialogTheme.copyWith(
            backgroundColor: const Color(0xFF0F0F0F),
          ),
        )
      : AppTheme.darkTheme,
  themeMode: appConfig.theme == 'light'
      ? ThemeMode.light
      : (appConfig.theme == 'dark' || appConfig.theme == 'amoled'
          ? ThemeMode.dark
          : ThemeMode.system),
  locale: Locale(appConfig.language),
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [
    Locale('vi', 'VN'),
    Locale('en', 'US'),
  ],
  home: const SplashScreen(),
);
```

#### [MODIFY] [profile_settings_list.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/profile/profile_settings_list.dart)
Modify build widgets to support the selector sheets.
```dart
// Modify _showCurrencyPicker to input dynamic symbol/code
void _showCurrencyPicker() {
  final codeCtrl = TextEditingController(text: appConfig.currencyCode);
  final symCtrl = TextEditingController(text: appConfig.currencySymbol);

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: const Text('Thiết lập tiền tệ'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: codeCtrl,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: const InputDecoration(labelText: 'Mã tiền tệ (VD: VND, USD)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: symCtrl,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: const InputDecoration(labelText: 'Kí hiệu hiển thị (VD: đ, \$)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        TextButton(
          onPressed: () async {
            final code = codeCtrl.text.trim();
            final symbol = symCtrl.text.trim();
            if (code.isNotEmpty && symbol.isNotEmpty) {
              await appConfig.setCurrency(code, symbol);
              await projectController.saveCurrencyToDb(code, symbol);
            }
            Navigator.pop(context);
          },
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
}

// Modify _showThemePicker to select System, Light, Dark, AMOLED
void _showThemeSelector() {
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption('system', 'Mặc định hệ thống'),
            _buildThemeOption('light', 'Giao diện Sáng'),
            _buildThemeOption('dark', 'Giao diện Tối'),
            _buildThemeOption('amoled', 'Giao diện AMOLED (Siêu tối)'),
          ],
        ),
      );
    },
  );
}

Widget _buildThemeOption(String key, String label) {
  return ListTile(
    title: Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
    trailing: appConfig.theme == key ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
    onTap: () async {
      await appConfig.setTheme(key);
      await projectController.saveThemeToDb(key);
      Navigator.pop(context);
    },
  );
}

// Wire Language to DB
void _showLanguagePicker() {
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Tiếng Việt'),
              trailing: appConfig.language == 'vi' ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
              onTap: () async {
                await appConfig.setLanguage('vi');
                await projectController.saveLanguageToDb('vi');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('English'),
              trailing: appConfig.language == 'en' ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
              onTap: () async {
                await appConfig.setLanguage('en');
                await projectController.saveLanguageToDb('en');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      );
    },
  );
}

// Modify import option to paste JSON string
void _showJsonImportDialog() {
  final tc = TextEditingController();
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: const Text('Nhập dữ liệu từ JSON'),
      content: TextField(
        controller: tc,
        maxLines: 6,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        decoration: InputDecoration(
          hintText: 'Dán mã sao lưu JSON tại đây...',
          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).dividerColor)),
          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
        TextButton(
          onPressed: () async {
            final jsonStr = tc.text.trim();
            if (jsonStr.isNotEmpty) {
              try {
                await projectController.importDatabaseJson(jsonStr);
                Navigator.pop(context);
                TopBanner.show(context, 'Nhập dữ liệu thành công!');
              } catch (e) {
                AppUI.showToast(context, 'Lỗi định dạng JSON không hợp lệ!', type: ToastType.error);
              }
            }
          },
          child: const Text('Nhập'),
        )
      ],
    ),
  );
}
```

---

### Appendix F: Item Forms & "Variant" Layout Upgrades

#### [MODIFY] [create_item_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/create_item_screen.dart)
Modify calculations, variant layout, and UoM dropdown suggestions.
```dart
// Modify _CreateItemScreenState to include steppers, variants, calculations, and Autocomplete:
class _CreateItemScreenState extends State<CreateItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();
  final _unitController = TextEditingController(text: 'Cái');
  final _variantController = TextEditingController(); // Variant replaces category text controller (no default text placeholder)
  double _subtotal = 0.0;

  @override
  void initState() {
    super.initState();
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
    _quantityController.dispose();
    _unitPriceController.dispose();
    _unitController.dispose();
    _variantController.dispose();
    super.dispose();
  }

  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      final quantity = double.tryParse(_quantityController.text.trim()) ?? 0.0;
      final unitPrice = CurrencyInputFormatter.extractDouble(_unitPriceController.text.trim());
      final unit = _unitController.text.trim();

      // Check if unit is new and prompt user to save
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

      final newItem = OrderItem(
        id: const Uuid().v4(),
        orderId: widget.orderId,
        name: _nameController.text.trim(),
        category: 'Chung', // Set category silently behind the scenes for analytics consistency
        quantity: quantity,
        unitPrice: unitPrice,
        unit: unit,
        variant: _variantController.text.trim().isEmpty ? null : _variantController.text.trim(), // Optional variant, no default placeholder
      );

      await projectController.addItemToOrder(newItem, projectId: widget.projectId);
      if (mounted) Navigator.pop(context);
    }
  }

  // Inside build column, replace quantity/unit inputs and add calculations / steppers:
  // ...
  // Quantity Stepper & Autocomplete Row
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
  // Add Variant field input (replaces Phân loại)
  TextFormField(
    controller: _variantController,
    style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
    decoration: _inputDecoration('Biến thể / Variant (VD: M3, Đỏ, Dài 2m...)'),
  ),
  const SizedBox(height: 16),
  // ... (UnitPrice Field remains)
  const SizedBox(height: 16),
  // Live Subtotal Display panel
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
  const SizedBox(height: 24),
}
```

Similarly, apply the field changes to [edit_item_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/edit_item_screen.dart). Load `_variantController = TextEditingController(text: widget.item.variant ?? '');` inside `initState()`.

#### [MODIFY] [order_item_card.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/cards/order_item_card.dart)
Display the variant text badge under the name if present.
```dart
// Update Column building item descriptions:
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
      if (item.variant != null && item.variant!.isNotEmpty) ...[
        const SizedBox(height: 2),
        Text(
          'Biến thể: ${item.variant}',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
            fontSize: 12,
            fontWeight: FontWeight.w500,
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

### Appendix G: Group Management & Gate Logic

#### [MODIFY] [order_items_list.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/order_items_list.dart)
```dart
// Modify _OrderItemsListState to add helper computations, Ungroup, and Move dialog:
class _OrderItemsListState extends State<OrderItemsList> {
  final Set<String> _selectedItemIds = {};
  int? _lastSelectedIndex;

  void _ungroupSelectedItems() async {
    if (_selectedItemIds.isEmpty) return;

    List<ItemGroup> newGroups = [];
    for (var g in widget.order.groups) {
      final remainingItemIds = g.itemIds.where((id) => !_selectedItemIds.contains(id)).toList();
      if (remainingItemIds.isNotEmpty) {
        newGroups.add(g.copyWith(itemIds: remainingItemIds));
      }
    }

    final updatedOrder = widget.order.copyWith(groups: newGroups);
    await projectController.updateOrder(updatedOrder);
    await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);

    setState(() {
      _selectedItemIds.clear();
    });
    TopBanner.show(context, 'Đã hủy gộp các sản phẩm được chọn');
  }

  void _moveSelectedItemsToGroup() {
    if (_selectedItemIds.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Di chuyển vào nhóm'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.order.groups.map((group) {
              return ListTile(
                title: Text(group.name),
                onTap: () async {
                  Navigator.pop(context);

                  List<ItemGroup> newGroups = [];
                  for (var g in widget.order.groups) {
                    var items = g.itemIds.where((id) => !_selectedItemIds.contains(id)).toList();
                    if (g.id == group.id) {
                      items = {...g.itemIds, ..._selectedItemIds}.toList();
                    }
                    if (items.isNotEmpty) {
                      newGroups.add(g.copyWith(itemIds: items));
                    }
                  }

                  final updatedOrder = widget.order.copyWith(groups: newGroups);
                  await projectController.updateOrder(updatedOrder);
                  await projectController.recalculateOrderTotal(updatedOrder.projectId, updatedOrder.id);

                  setState(() {
                    _selectedItemIds.clear();
                  });
                  TopBanner.show(context, 'Đã di chuyển vào nhóm ${group.name}');
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  void _editGroup(ItemGroup group) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateItemGroupBottomSheet(
        order: widget.order,
        selectedItemIds: group.itemIds,
        group: group,
      ),
    );
  }

  // Inside build method, evaluate selection gate checks:
  @override
  Widget build(BuildContext context) {
    // Selection compositions
    List<String> selectedGrouped = [];
    List<String> selectedUngrouped = [];
    Set<String> selectedGroupsIds = {};

    for (var itemId in _selectedItemIds) {
      bool isGrouped = false;
      for (var group in widget.order.groups) {
        if (group.itemIds.contains(itemId)) {
          selectedGrouped.add(itemId);
          selectedGroupsIds.add(group.id);
          isGrouped = true;
          break;
        }
      }
      if (!isGrouped) {
        selectedUngrouped.add(itemId);
      }
    }

    bool showCreateGroup = _selectedItemIds.isNotEmpty && (selectedUngrouped.isNotEmpty || selectedGroupsIds.length >= 2);
    bool showUngroup = _selectedItemIds.isNotEmpty && selectedGrouped.isNotEmpty;
    bool showMove = _selectedItemIds.isNotEmpty && widget.order.groups.isNotEmpty;

    // Inside row displaying actions:
    Row(
      children: [
        if (showCreateGroup)
          TextButton.icon(
            onPressed: _createGroup,
            icon: const Icon(Icons.group_work_outlined),
            label: const Text('Gộp nhóm'),
          ),
        if (showMove)
          TextButton.icon(
            onPressed: _moveSelectedItemsToGroup,
            icon: const Icon(Icons.drive_file_move_outlined),
            label: const Text('Di chuyển'),
          ),
        if (showUngroup)
          TextButton.icon(
            onPressed: _ungroupSelectedItems,
            icon: const Icon(Icons.layers_clear_outlined),
            label: const Text('Hủy gộp'),
          ),
        Checkbox(
          value: allSelected,
          onChanged: _selectAll,
        ),
      ],
    )
  }
}
```

Update item group header in `order_items_list.dart` to add the Edit Button:
```dart
// Inside group container builder:
Container(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  decoration: BoxDecoration(
    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
  ),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: Text(
          group.name,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.primary),
            onPressed: () => _editGroup(group),
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _deleteGroup(group),
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
        ],
      ),
    ],
  ),
),
```

Update the items group footer block inside `order_items_list.dart` to display group expenses:
```dart
// Inside group container bottom panel:
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Display group addition expenses
      ...group.addExpenses.map((exp) {
        double val = exp.evaluate(groupSubtotal);
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${exp.name}:', style: const TextStyle(fontSize: 13, color: Colors.white70)),
              Text('+ ${AppFormat.currency(val)}', style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
        );
      }),
      // Display group deduction expenses
      ...group.subExpenses.map((exp) {
        double val = exp.evaluate(groupSubtotal);
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${exp.name}:', style: const TextStyle(fontSize: 13, color: Colors.white70)),
              Text('- ${AppFormat.currency(val.abs())}', style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
        );
      }),
      if (group.addExpenses.isNotEmpty || group.subExpenses.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Divider(color: Theme.of(context).dividerColor),
        ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Tổng nhóm:',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            AppFormat.currency(group.calculateGroupTotal(groupSubtotal)),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      )
    ],
  ),
)
```

Also add `cleanGroups` many-to-one validator helper in [create_item_group_bottom_sheet.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/modals/create_item_group_bottom_sheet.dart):
```dart
List<ItemGroup> cleanGroups(List<ItemGroup> groups, List<String> movedItemIds, {String? targetGroupId}) {
  List<ItemGroup> newGroups = [];
  for (var g in groups) {
    if (g.id == targetGroupId) {
      final newItemIds = {...g.itemIds, ...movedItemIds}.toList();
      newGroups.add(g.copyWith(itemIds: newItemIds));
    } else {
      final newItemIds = g.itemIds.where((id) => !movedItemIds.contains(id)).toList();
      if (newItemIds.isNotEmpty) {
        newGroups.add(g.copyWith(itemIds: newItemIds));
      }
    }
  }
  return newGroups;
}
```

---

### Appendix H: Group Expenses Display & Order Calculations

#### [MODIFY] [order_cost_summary.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/orders/details/order_cost_summary.dart)
Modify cost breakdown layout formatting.
```dart
@override
Widget build(BuildContext context) {
  final itemsList = projectController.itemsMap[order.projectId]?.where((i) => i.orderId == order.id).toList() ?? [];

  double ungroupedSum = 0.0;
  for (var item in itemsList) {
    bool inGroup = order.groups.any((g) => g.itemIds.contains(item.id));
    if (!inGroup) ungroupedSum += item.totalPrice;
  }

  double groupsSum = 0.0;
  List<Map<String, dynamic>> groupDetails = [];
  for (var group in order.groups) {
    double groupSubtotal = 0.0;
    for (var itemId in group.itemIds) {
      final item = itemsList.where((i) => i.id == itemId).firstOrNull;
      if (item != null) groupSubtotal += item.totalPrice;
    }
    double groupTotal = group.calculateGroupTotal(groupSubtotal);
    groupsSum += groupTotal;
    groupDetails.add({
      'name': group.name,
      'total': groupTotal,
    });
  }

  double baseTotal = ungroupedSum + groupsSum;
  double runningTotal = baseTotal;

  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Theme.of(context).dividerColor, width: 1),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Display ungrouped items subtotal
        if (ungroupedSum > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Vật tư lẻ (chưa gộp)', style: TextStyle(fontSize: 14)),
                Text(AppFormat.currency(ungroupedSum), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        // Display each group subtotal
        ...groupDetails.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tổng nhóm: ${g['name']}', style: const TextStyle(fontSize: 14)),
                  Text(AppFormat.currency(g['total']), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            )),
        // Display base subtotal
        if (order.groups.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Divider(color: Theme.of(context).dividerColor),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Tổng phụ đơn hàng', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              Text(AppFormat.currency(baseTotal), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Divider(color: Theme.of(context).dividerColor),
          ),
        ] else ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Thành tiền sản phẩm', style: TextStyle(fontSize: 14)),
              Text(AppFormat.currency(order.goodsTotal), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
        // Display order expenses
        ...order.expenses.map((expense) {
          double expValue = expense.evaluate(runningTotal);
          runningTotal += expValue;

          // Prevent -0 đ display
          double displayVal = expValue.abs() < 0.01 ? 0.0 : expValue;
          String prefix = displayVal > 0 ? '+' : '';

          return Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${expense.name} ${expense.isPercentage ? '(${expense.value}%)' : ''}',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 13),
                ),
                Text(
                  '$prefix${AppFormat.currency(displayVal)}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        }),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Divider(color: Theme.of(context).dividerColor, height: 1),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Tổng tiền', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              AppFormat.currency(order.totalAmount),
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ],
    ),
  );
}
```

---

### Appendix I: Payment Details Screen & Dropdown Quick Status

Create a new file: `lib/views/screens/orders/payment_detail_screen.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/status_helpers.dart';
import '../../../utils/ui_helpers.dart';
import '../../../utils/app_format.dart';
import '../../../utils/currency_formatter.dart';
import '../../widgets/cards/bento_card.dart';

class PaymentDetailScreen extends StatefulWidget {
  final String paymentId;
  final String orderId;

  const PaymentDetailScreen({
    super.key,
    required this.paymentId,
    required this.orderId,
  });

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _amountController;
  late TextEditingController _transactionIdController;
  late TextEditingController _noteController;
  late TextEditingController _purchaserController;
  late TextEditingController _accountNumberController;

  late PaymentMethod _method;
  late PaymentStatus _status;
  late DateTime _transactionDate;

  @override
  void initState() {
    super.initState();
    final payment = _getPayment();
    _amountController = TextEditingController(text: CurrencyInputFormatter.formatDouble(payment.amount));
    _transactionIdController = TextEditingController(text: payment.transactionId);
    _noteController = TextEditingController(text: payment.note ?? '');
    _purchaserController = TextEditingController(text: payment.purchaser ?? '');
    _accountNumberController = TextEditingController(text: payment.accountNumber ?? '');

    _method = payment.method;
    _status = payment.status;
    _transactionDate = payment.transactionDate;
  }

  Payment _getPayment() {
    final order = projectController.orders.firstWhere((o) => o.id == widget.orderId);
    return projectController.getPaymentsForOrder(widget.orderId).firstWhere((p) => p.id == widget.paymentId);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transactionIdController.dispose();
    _noteController.dispose();
    _purchaserController.dispose();
    _accountNumberController.dispose();
    super.dispose();
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      final payment = _getPayment();
      final double newAmount = CurrencyInputFormatter.extractDouble(_amountController.text.trim());

      if (_status == PaymentStatus.completed && payment.status != PaymentStatus.completed) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Xác nhận hoàn tất thanh toán'),
            content: const Text('Are you sure you want to mark payment as "Complete"? You cannot delete this transaction afterwards.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đồng ý')),
            ],
          ),
        );
        if (confirm != true) return;
      }

      final updatedPayment = payment.copyWith(
        amount: newAmount,
        method: _method,
        status: _status,
        transactionId: _transactionIdController.text.trim(),
        note: _noteController.text.trim(),
        purchaser: _purchaserController.text.trim().isEmpty ? null : _purchaserController.text.trim(),
        accountNumber: _accountNumberController.text.trim().isEmpty ? null : _accountNumberController.text.trim(),
        transactionDate: _transactionDate,
      );

      final oldStatus = payment.status;
      await projectController.updatePayment(updatedPayment, oldStatus: oldStatus);
      
      setState(() {
        _isEditing = false;
      });
      if (mounted) {
        AppUI.showToast(context, 'Cập nhật thanh toán thành công!', type: ToastType.success);
      }
    }
  }

  void _deletePayment() async {
    final payment = _getPayment();
    if (payment.status == PaymentStatus.completed) {
      AppUI.showToast(context, 'Không thể xóa giao dịch đã hoàn tất!', type: ToastType.error);
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa giao dịch?'),
        content: const Text('Bạn có chắc chắn muốn xóa giao dịch này?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      await projectController.deletePayment(payment.id);
      if (mounted) {
        Navigator.pop(context);
        AppUI.showToast(context, 'Đã xóa giao dịch thành công!', type: ToastType.success);
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Theme.of(context).dividerColor,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  @override
  Widget build(BuildContext context) {
    final payment = _getPayment();
    final order = projectController.orders.firstWhere((o) => o.id == widget.orderId);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Chi tiết Giao dịch'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => setState(() => _isEditing = true),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _isEditing ? _buildEditForm(order) : _buildReadOnlyDetails(payment),
        ),
      ),
    );
  }

  Widget _buildReadOnlyDetails(Payment payment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BentoCard(
          title: 'Tổng quan giao dịch',
          icon: Icons.monetization_on_outlined,
          child: Column(
            children: [
              _buildDetailRow('Số tiền:', AppFormat.currency(payment.amount), isHighlight: true),
              _buildDetailRow('Trạng thái:', paymentStatusToString(payment.status)),
              _buildDetailRow('Phương thức:', paymentMethodToString(payment.method)),
              _buildDetailRow('Ngày GD:', DateFormat('dd/MM/yyyy HH:mm').format(payment.transactionDate)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BentoCard(
          title: 'Chi tiết tài khoản',
          icon: Icons.account_balance_wallet_outlined,
          child: Column(
            children: [
              _buildDetailRow('Mã GD:', payment.transactionId.isEmpty ? 'Không có' : payment.transactionId),
              _buildDetailRow('Người mua:', payment.purchaser ?? 'Chưa khai báo'),
              _buildDetailRow('Số tài khoản:', payment.accountNumber ?? 'Chưa khai báo'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BentoCard(
          title: 'Ghi chú / Lý do chi',
          icon: Icons.description_outlined,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Text(
              payment.note ?? 'Không có ghi chú',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditForm(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          decoration: _inputDecoration('Số tiền'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<PaymentMethod>(
          value: _method,
          dropdownColor: Theme.of(context).cardColor,
          decoration: _inputDecoration('Phương thức'),
          items: PaymentMethod.values.map((m) => DropdownMenuItem(value: m, child: Text(paymentMethodToString(m)))).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _method = val);
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<PaymentStatus>(
          value: _status,
          dropdownColor: Theme.of(context).cardColor,
          decoration: _inputDecoration('Trạng thái'),
          items: getValidNextPaymentStatuses(payment.status, orderStatus: order.orderStatus)
              .map((s) => DropdownMenuItem(value: s, child: Text(paymentStatusToString(s))))
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _status = val);
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _purchaserController,
          decoration: _inputDecoration('Người mua (Tùy chọn)'),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _accountNumberController,
          decoration: _inputDecoration('Số tài khoản / thẻ (Tùy chọn)'),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _transactionIdController,
          decoration: _inputDecoration('Mã giao dịch'),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: _inputDecoration('Ghi chú / lý do chi'),
          maxLines: 2,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _isEditing = false),
                child: const Text('Hủy'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _saveChanges,
                child: const Text('Lưu'),
              ),
            ),
          ],
        ),
        if (payment.status != PaymentStatus.completed) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _deletePayment,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('Xóa giao dịch này', style: TextStyle(color: Colors.red)),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.white70)),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 16 : 14,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
              color: isHighlight ? Theme.of(context).colorScheme.primary : Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
```

#### [MODIFY] [payment_item_card.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/widgets/cards/payment_item_card.dart)
Modify status widget and add dropdown with confirm protection.
```dart
class PaymentItemCard extends StatelessWidget {
  final Payment p;
  final Order order; // Pass current order context
  final VoidCallback? onTap;

  const PaymentItemCard({super.key, required this.p, required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    Color statusColor = Theme.of(context).colorScheme.primary;
    if (p.status == PaymentStatus.failed) statusColor = Theme.of(context).colorScheme.error;
    if (p.status == PaymentStatus.inProgress) statusColor = const Color(0xFFFFC107);
    if (p.status == PaymentStatus.notStarted) statusColor = Colors.white54;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${dateFormatter.format(p.transactionDate)} - ${paymentMethodToString(p.method)}',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
                ),
                // Render dropdown button for status
                DropdownButtonHideUnderline(
                  child: DropdownButton<PaymentStatus>(
                    value: p.status,
                    dropdownColor: Theme.of(context).cardColor,
                    style: TextStyle(color: statusColor, fontSize: 13, fontWeight: FontWeight.bold),
                    icon: const Icon(Icons.arrow_drop_down, size: 18),
                    onChanged: (newStatus) async {
                      if (newStatus == null || newStatus == p.status) return;

                      if (newStatus == PaymentStatus.completed) {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Xác nhận hoàn tất thanh toán'),
                            content: const Text('Are you sure you want to mark payment as "Complete"? You cannot delete this transaction afterwards.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đồng ý')),
                            ],
                          ),
                        );
                        if (confirm != true) return;
                      }

                      final oldStatus = p.status;
                      p.status = newStatus;
                      await projectController.updatePayment(p, oldStatus: oldStatus);
                    },
                    items: getValidNextPaymentStatuses(p.status, orderStatus: order.orderStatus).map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(paymentStatusToString(status)),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    p.note ?? 'Không có lý do',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppFormat.currency(p.amount),
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 18, color: Colors.white54),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### Appendix J: Generic Status Confirmation Helper

Add a generic confirm warning popup when setting Cancelled, Failed, or Completed order statuses inside [order_detail_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/order_detail_screen.dart) and [edit_order_screen.dart](file:///mnt/DATA/DATA/Github/Android/SmartCart-main/lib/views/screens/orders/edit_order_screen.dart).

```dart
void _showStatusConfirmDialog(Order order, OrderStatus newStatus) async {
  String warning = "Bạn có chắc chắn muốn chuyển trạng thái?";
  
  if (newStatus == OrderStatus.completed) {
    warning = "Are you sure you want to mark this order as \"Completed\"? The system will record changes when you edit a completed order.";
  } else if (newStatus == OrderStatus.cancelled) {
    warning = "Are you sure you want to mark this order as \"Cancelled\"? You cannot undo this action.";
  } else if (newStatus == OrderStatus.failed) {
    warning = "Are you sure you want to mark this order as \"Failed\"? You cannot undo this action.";
  }

  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Xác nhận trạng thái'),
      content: Text(warning),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Đồng ý')),
      ],
    ),
  );

  if (confirm == true) {
    _updateStatus(order, newStatus);
  }
}
```
