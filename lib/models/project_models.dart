import 'package:uuid/uuid.dart';
import '../services/app_config.dart';

enum ProjectStatus { planned, inProgress, completed, cancelled }

enum OrderStatus {
  notStarted,
  processing,
  shipping,
  completed,
  cancelled,
  failed,
  resolving,
}

enum PaymentStatus {
  notStarted,
  inProgress,
  completed,
  cancelled,
  failed,
  resolving,
}

enum PaymentMethod { bankTransfer, cash, eWallet, creditCard, other }

class OrderExpense {
  final String id;
  String name;
  double value;
  String? formula;
  String operant;
  bool isPercentage;

  OrderExpense({
    String? id,
    required this.name,
    required this.value,
    this.formula,
    this.operant = '+',
    this.isPercentage = false,
  }) : id = id ?? const Uuid().v4();

  double evaluate(double basePrice) {
    double safeBase = basePrice < 0 ? 0 : basePrice;
    double calculatedValue = isPercentage ? (safeBase * value / 100) : value;
    if (operant == '-') {
      return -calculatedValue;
    }
    return calculatedValue;
  }

  OrderExpense copyWith({
    String? id,
    String? name,
    double? value,
    String? formula,
    String? operant,
    bool? isPercentage,
  }) {
    return OrderExpense(
      id: id ?? this.id,
      name: name ?? this.name,
      value: value ?? this.value,
      formula: formula ?? this.formula,
      operant: operant ?? this.operant,
      isPercentage: isPercentage ?? this.isPercentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'value': value,
      'formula': formula,
      'operant': operant,
      'isPercentage': isPercentage,
    };
  }

  factory OrderExpense.fromJson(Map<String, dynamic> json) {
    return OrderExpense(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      formula: json['formula'] as String?,
      operant: json['operant'] as String? ?? '+',
      isPercentage: json['isPercentage'] as bool? ?? false,
    );
  }
}

class ItemGroup {
  final String id;
  String name;
  List<String> itemIds;
  List<OrderExpense> addExpenses;
  List<OrderExpense> subExpenses;

  ItemGroup({
    String? id,
    required this.name,
    this.itemIds = const [],
    this.addExpenses = const [],
    this.subExpenses = const [],
  }) : id = id ?? const Uuid().v4();

  double calculateGroupTotal(double itemsSubtotal) {
    double total = itemsSubtotal;
    for (var expense in addExpenses) {
      total += expense.evaluate(itemsSubtotal);
    }
    for (var expense in subExpenses) {
      total += expense.evaluate(itemsSubtotal);
    }
    if (total < 0) return 0.0;
    return total;
  }

  ItemGroup copyWith({
    String? id,
    String? name,
    List<String>? itemIds,
    List<OrderExpense>? addExpenses,
    List<OrderExpense>? subExpenses,
  }) {
    return ItemGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      itemIds: itemIds ?? this.itemIds,
      addExpenses: addExpenses ?? this.addExpenses,
      subExpenses: subExpenses ?? this.subExpenses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'itemIds': itemIds,
      'addExpenses': addExpenses.map((e) => e.toJson()).toList(),
      'subExpenses': subExpenses.map((e) => e.toJson()).toList(),
    };
  }

  factory ItemGroup.fromJson(Map<String, dynamic> json) {
    return ItemGroup(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      itemIds: (json['itemIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      addExpenses: (json['addExpenses'] as List<dynamic>?)?.map((e) => OrderExpense.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      subExpenses: (json['subExpenses'] as List<dynamic>?)?.map((e) => OrderExpense.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    );
  }
}
class Project {
  final String id;
  String name;
  String? description;
  double budget;
  String currency;
  DateTime startDate;
  DateTime endDate;
  ProjectStatus status;
  List<String> memberEmails;
  Map<String, String> roles;
  String type;

  Project({
    String? id,
    required this.name,
    this.description,
    required this.budget,
    this.currency = 'VND',
    required this.startDate,
    required this.endDate,
    this.status = ProjectStatus.planned,
    this.memberEmails = const [],
    this.roles = const {},
    this.type = 'Khác',
  }) : id = id ?? const Uuid().v4();

  Project copyWith({
    String? id,
    String? name,
    String? description,
    double? budget,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    ProjectStatus? status,
    List<String>? memberEmails,
    Map<String, String>? roles,
    String? type,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      budget: budget ?? this.budget,
      currency: currency ?? this.currency,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      memberEmails: memberEmails ?? this.memberEmails,
      roles: roles ?? this.roles,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'budget': budget,
      'currency': currency,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status.name,
      'memberEmails': memberEmails,
      'roles': roles,
      'type': type,
    };
  }

  factory Project.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return Project(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'VND',
      startDate: parseDate(json['startDate']),
      endDate: parseDate(json['endDate']),
      status: ProjectStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ProjectStatus.planned,
      ),
      memberEmails:
          (json['memberEmails'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      roles:
          (json['roles'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value.toString()),
          ) ??
          {},
      type: json['type'] as String? ?? 'Khác',
    );
  }
}

class Order {
  final String id;
  final String projectId;
  String name;
  String supplier;
  DateTime orderDate;
  OrderStatus orderStatus;
  PaymentStatus paymentStatus;
  double goodsTotal;
  double calculatedTotal;
  List<OrderExpense> expenses;
  List<ItemGroup> groups;
  String? note;
  String? creatorName;
  String? failedReason;
  bool isScam;
  String? resolutionTask;
  String goodsType;
  PaymentMethod expectedPaymentMethod;
  List<String> invoiceUrls;
  String currency;
  double exchangeRate;

  Order({
    String? id,
    required this.projectId,
    required this.name,
    required this.supplier,
    required this.orderDate,
    this.orderStatus = OrderStatus.notStarted,
    this.paymentStatus = PaymentStatus.notStarted,
    this.goodsTotal = 0.0,
    this.calculatedTotal = 0.0,
    List<OrderExpense>? expenses,
    this.groups = const [],
    this.note,
    this.creatorName,
    this.failedReason,
    this.isScam = false,
    this.resolutionTask,
    this.goodsType = 'Thiết bị hàn',
    this.expectedPaymentMethod = PaymentMethod.bankTransfer,
    this.invoiceUrls = const [],
    this.currency = 'VND',
    this.exchangeRate = 25400.0,
  })  : id = id ?? const Uuid().v4(),
        expenses = expenses ??
            [
              OrderExpense(name: 'VAT', value: 0.0, isPercentage: true, operant: '+'),
              OrderExpense(name: 'Shipping', value: 0.0, isPercentage: false, operant: '+'),
              OrderExpense(name: 'Discount', value: 0.0, isPercentage: false, operant: '-'),
            ];

  double get totalAmount => calculatedTotal;

  double calculateTotal(List<OrderItem> allItems) {
    double total = 0.0;

    for (var group in groups) {
      double groupSubtotal = 0.0;
      for (var itemId in group.itemIds) {
        final item = allItems.where((i) => i.id == itemId).firstOrNull;
        if (item != null) {
          groupSubtotal += item.totalPrice;
        }
      }
      total += group.calculateGroupTotal(groupSubtotal);
    }

    double nonGroupedSubtotal = 0.0;
    for (var item in allItems) {
      bool inGroup = groups.any((g) => g.itemIds.contains(item.id));
      if (!inGroup) nonGroupedSubtotal += item.totalPrice;
    }
    total += nonGroupedSubtotal;

    for (var exp in expenses) {
      total += exp.evaluate(total);
    }

    if (total < 0) return 0.0;
    return total;
  }

  Order copyWith({
    String? id,
    String? projectId,
    String? name,
    String? supplier,
    DateTime? orderDate,
    OrderStatus? orderStatus,
    PaymentStatus? paymentStatus,
    double? goodsTotal,
    double? calculatedTotal,
    List<OrderExpense>? expenses,
    List<ItemGroup>? groups,
    String? note,
    String? creatorName,
    String? failedReason,
    bool? isScam,
    String? resolutionTask,
    String? goodsType,
    PaymentMethod? expectedPaymentMethod,
    List<String>? invoiceUrls,
    String? currency,
    double? exchangeRate,
  }) {
    return Order(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      name: name ?? this.name,
      supplier: supplier ?? this.supplier,
      orderDate: orderDate ?? this.orderDate,
      orderStatus: orderStatus ?? this.orderStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      goodsTotal: goodsTotal ?? this.goodsTotal,
      calculatedTotal: calculatedTotal ?? this.calculatedTotal,
      expenses: expenses ?? this.expenses,
      groups: groups ?? this.groups,
      note: note ?? this.note,
      creatorName: creatorName ?? this.creatorName,
      failedReason: failedReason ?? this.failedReason,
      isScam: isScam ?? this.isScam,
      resolutionTask: resolutionTask ?? this.resolutionTask,
      goodsType: goodsType ?? this.goodsType,
      expectedPaymentMethod:
          expectedPaymentMethod ?? this.expectedPaymentMethod,
      invoiceUrls: invoiceUrls ?? this.invoiceUrls,
      currency: currency ?? this.currency,
      exchangeRate: exchangeRate ?? this.exchangeRate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectId': projectId,
      'name': name,
      'supplier': supplier,
      'orderDate': orderDate.toIso8601String(),
      'orderStatus': orderStatus.name,
      'paymentStatus': paymentStatus.name,
      'goodsTotal': goodsTotal,
      'calculatedTotal': calculatedTotal,
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'groups': groups.map((g) => g.toJson()).toList(),
      'note': note,
      'creatorName': creatorName,
      'failedReason': failedReason,
      'isScam': isScam,
      'resolutionTask': resolutionTask,
      'goodsType': goodsType,
      'expectedPaymentMethod': expectedPaymentMethod.name,
      'invoiceUrls': invoiceUrls,
      'currency': currency,
      'exchangeRate': exchangeRate,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic val) {
      if (val == null) return DateTime.now();
      if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
      return DateTime.now();
    }

    return Order(
      id: json['id'] as String?,
      projectId: json['projectId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      supplier: json['supplier'] as String? ?? '',
      orderDate: parseDate(json['orderDate']),
      orderStatus: OrderStatus.values.firstWhere(
        (e) => e.name == json['orderStatus'],
        orElse: () => OrderStatus.notStarted,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == json['paymentStatus'],
        orElse: () => PaymentStatus.notStarted,
      ),
      goodsTotal: (json['goodsTotal'] as num?)?.toDouble() ?? 0.0,
      calculatedTotal: (json['calculatedTotal'] as num?)?.toDouble() ?? 0.0,
      expenses: (json['expenses'] as List<dynamic>?)?.map((e) => OrderExpense.fromJson(e as Map<String, dynamic>)).toList(),
      groups: (json['groups'] as List<dynamic>?)?.map((e) => ItemGroup.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      note: json['note'] as String?,
      creatorName: json['creatorName'] as String?,
      failedReason: json['failedReason'] as String?,
      isScam: json['isScam'] as bool? ?? false,
      resolutionTask: json['resolutionTask'] as String?,
      goodsType: json['goodsType'] as String? ?? 'Thiết bị hàn',
      expectedPaymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == json['expectedPaymentMethod'],
        orElse: () => PaymentMethod.bankTransfer,
      ),
      invoiceUrls: (json['invoiceUrls'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      currency: json['currency'] as String? ?? 'VND',
      exchangeRate: ((json['exchangeRate'] as num?)?.toDouble() ?? 0.0) > 0
          ? (json['exchangeRate'] as num).toDouble()
          : appConfig.getRate(json['currency'] as String? ?? 'VND'),
    );
  }

}

class OrderItem {
  final String id;
  final String orderId;
  String name;
  String category;
  String? form;
  String? variant;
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
  String? purchaser;
  String? accountNumber;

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
