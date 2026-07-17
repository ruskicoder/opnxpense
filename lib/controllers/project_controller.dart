import 'dart:convert';
import 'dart:async';
import 'package:uuid/uuid.dart';
import '../models/project_models.dart';
import 'project_controller_base.dart';
import 'mixins/project_mixin.dart';
import 'mixins/order_mixin.dart';
import 'mixins/item_mixin.dart';
import 'mixins/payment_mixin.dart';
import '../services/app_config.dart';

class ProjectController extends ProjectControllerBase
    with ProjectMixin, OrderMixin, ItemMixin, PaymentMixin {

  ProjectController() {
    initData();
  }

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

  double getTotalBudget() {
    return projectsList.fold(0, (sum, project) => sum + project.budget);
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    // AppNotifications are no longer in SQLite, so we can ignore or remove this later.
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  Future<void> refreshData() async {
    await initData();
  }

  Future<void> clearAllData() async {
    await db.clearAllData();
    projectsList.clear();
    ordersMap.clear();
    itemsMap.clear();
    paymentsMap.clear();
    notifications.clear();
    notifyListeners();
  }

  Future<String> exportDatabaseJson() async {
    final Map<String, dynamic> data = {
      'projects': projectsList.map((e) => e.toJson()).toList(),
      'orders': [],
      'items': [],
      'payments': []
    };
    for (var oList in ordersMap.values) {
      data['orders'].addAll(oList.map((e) => e.toJson()));
    }
    for (var iList in itemsMap.values) {
      data['items'].addAll(iList.map((e) => e.toJson()));
    }
    for (var pList in paymentsMap.values) {
      data['payments'].addAll(pList.map((e) => e.toJson()));
    }
    return jsonEncode(data);
  }

  Future<void> importProjectsFromCsv(String csvString) async {
    final lines = csvString.split('\n');
    final uuid = const Uuid();
    for (var line in lines) {
      if (line.trim().isEmpty) continue;
      final parts = line.split(',');
      if (parts.length >= 2) {
        final name = parts[0].trim();
        final budget = double.tryParse(parts[1].trim()) ?? 0.0;
        final now = DateTime.now();
        final project = Project(
          id: uuid.v4(),
          name: name,
          budget: budget,
          startDate: now,
          endDate: now.add(const Duration(days: 30)),
        );
        await db.saveProject(project);
      }
    }
    await refreshData();
  }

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

  Future<void> convertDefaultCurrencyOptionA(String oldCurrency, String newCurrency) async {
    final oldRate = appConfig.getRate(oldCurrency);
    final newRate = appConfig.getRate(newCurrency);
    final multiplier = newRate / oldRate;

    // Convert projects
    for (var i = 0; i < projectsList.length; i++) {
      final p = projectsList[i];
      final updatedP = p.copyWith(budget: p.budget * multiplier, currency: newCurrency);
      projectsList[i] = updatedP;
      await db.saveProject(updatedP);
    }

    // Convert all orders and items
    for (var projectId in ordersMap.keys) {
      final oList = ordersMap[projectId] ?? [];
      for (var j = 0; j < oList.length; j++) {
        final order = oList[j];
        final orderMultiplier = newRate / order.exchangeRate;
        
        final updatedOrder = order.copyWith(
          goodsTotal: order.goodsTotal * orderMultiplier,
          calculatedTotal: order.calculatedTotal * orderMultiplier,
          currency: newCurrency,
          exchangeRate: newRate,
        );
        oList[j] = updatedOrder;
        await db.saveOrder(updatedOrder);

        // Convert order items
        final items = await db.getItems(order.id);
        for (var item in items) {
          final updatedItem = item.copyWith(unitPrice: item.unitPrice * orderMultiplier);
          await db.saveItem(updatedItem);
        }
      }
    }
    await refreshData();
  }

  Future<void> convertDefaultCurrencyOptionB(String oldCurrency, String newCurrency) async {
    final oldRate = appConfig.getRate(oldCurrency);
    final newRate = appConfig.getRate(newCurrency);
    final multiplier = newRate / oldRate;

    // Convert projects
    for (var i = 0; i < projectsList.length; i++) {
      final p = projectsList[i];
      final updatedP = p.copyWith(budget: p.budget * multiplier, currency: newCurrency);
      projectsList[i] = updatedP;
      await db.saveProject(updatedP);
    }

    // Convert only non-custom orders (where currency matches old default)
    for (var projectId in ordersMap.keys) {
      final oList = ordersMap[projectId] ?? [];
      for (var j = 0; j < oList.length; j++) {
        final order = oList[j];
        if (order.currency == oldCurrency) {
          final updatedOrder = order.copyWith(
            goodsTotal: order.goodsTotal * multiplier,
            calculatedTotal: order.calculatedTotal * multiplier,
            currency: newCurrency,
            exchangeRate: newRate,
          );
          oList[j] = updatedOrder;
          await db.saveOrder(updatedOrder);

          // Convert order items
          final items = await db.getItems(order.id);
          for (var item in items) {
            final updatedItem = item.copyWith(unitPrice: item.unitPrice * multiplier);
            await db.saveItem(updatedItem);
          }
        }
      }
    }
    await refreshData();
  }
}
