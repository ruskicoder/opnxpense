import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../models/project_models.dart';
import '../../models/notification_models.dart';
import '../../utils/status_helpers.dart';
import '../../utils/app_format.dart';
import '../project_controller_base.dart';
import '../../services/app_config.dart';
import '../../services/app_localizations.dart';


mixin OrderMixin on ProjectControllerBase {
  List<Order> getOrdersForProject(String projectId) {
    return ordersMap[projectId] ?? [];
  }

  Future<void> addOrder(Order order) async {
    await db.saveOrder(order);
    if (ordersMap[order.projectId] == null) {
      ordersMap[order.projectId] = [];
    }
    ordersMap[order.projectId]!.add(order);
    
    addNotification(AppNotification(
      userEmail: 'admin',
      title: AppLocalizations.tr('new_order_noti_title'),
      body: AppLocalizations.tr('new_order_noti_body').replaceAll('{name}', order.name),
      projectId: order.projectId,
    ));

    notifyListeners();
  }

  Future<void> updateOrder(Order order, {OrderStatus? oldStatus}) async {
    await db.saveOrder(order);
    if (ordersMap[order.projectId] != null) {
      final index = ordersMap[order.projectId]!.indexWhere((o) => o.id == order.id);
      if (index != -1) {
        ordersMap[order.projectId]![index] = order;
        
        if (oldStatus != null && oldStatus != order.orderStatus) {
          addNotification(AppNotification(
            userEmail: 'admin',
            title: AppLocalizations.tr('update_order_noti_title'),
            body: AppLocalizations.tr('update_order_noti_body')
                .replaceAll('{name}', order.name)
                .replaceAll('{status}', orderStatusToString(order.orderStatus)),
            projectId: order.projectId,
          ));
        }

        notifyListeners();
      }
    }
  }

  Future<void> updateOrderCurrency(
    Order order,
    String targetCurrency, {
    required bool convertValues,
  }) async {
    final oldCurrency = order.currency;
    final targetRate = appConfig.getRate(targetCurrency);
    final oldRate = appConfig.getRate(oldCurrency);

    double rateRatio = 1.0;
    if (convertValues && oldRate > 0) {
      rateRatio = targetRate / oldRate;
    }

    final itemsList = itemsMap[order.projectId]?.where((i) => i.orderId == order.id).toList() ?? [];
    if (convertValues && rateRatio != 1.0) {
      for (var item in itemsList) {
        final updatedUnitPrice = AppFormat.roundMonetaryValue(item.unitPrice * rateRatio, targetCurrency);
        final updatedItem = item.copyWith(
          unitPrice: updatedUnitPrice,
        );
        await db.saveItem(updatedItem);
        final idx = itemsMap[order.projectId]?.indexWhere((i) => i.id == item.id) ?? -1;
        if (idx != -1) {
          itemsMap[order.projectId]![idx] = updatedItem;
        }
      }
    }

    List<OrderExpense> updatedExpenses = order.expenses;
    List<ItemGroup> updatedGroups = order.groups;

    if (convertValues && rateRatio != 1.0) {
      updatedExpenses = order.expenses.map((exp) {
        if (exp.isPercentage) return exp;
        return exp.copyWith(value: AppFormat.roundMonetaryValue(exp.value * rateRatio, targetCurrency));
      }).toList();

      updatedGroups = order.groups.map((group) {
        final List<OrderExpense> gAdd = group.addExpenses.map((exp) {
          if (exp.isPercentage) return exp;
          return exp.copyWith(value: AppFormat.roundMonetaryValue(exp.value * rateRatio, targetCurrency));
        }).toList();
        final List<OrderExpense> gSub = group.subExpenses.map((exp) {
          if (exp.isPercentage) return exp;
          return exp.copyWith(value: AppFormat.roundMonetaryValue(exp.value * rateRatio, targetCurrency));
        }).toList();
        return group.copyWith(addExpenses: gAdd, subExpenses: gSub);
      }).toList();
    }

    final paymentsList = paymentsMap[order.projectId]?.where((p) => p.orderId == order.id).toList() ?? [];
    if (convertValues && rateRatio != 1.0) {
      for (var p in paymentsList) {
        final updatedPayment = p.copyWith(amount: AppFormat.roundMonetaryValue(p.amount * rateRatio, targetCurrency));
        await db.savePayment(updatedPayment);
        final idx = paymentsMap[order.projectId]?.indexWhere((pay) => pay.id == p.id) ?? -1;
        if (idx != -1) {
          paymentsMap[order.projectId]![idx] = updatedPayment;
        }
      }
    }


    final updatedOrder = order.copyWith(
      currency: targetCurrency,
      exchangeRate: targetRate,
      expenses: updatedExpenses,
      groups: updatedGroups,
    );

    await updateOrder(updatedOrder);
    await recalculateOrderTotal(order.projectId, order.id);
  }

  Order? getOrderById(String orderId) {
    String? projectId = getProjectIdForOrder(orderId);
    if (projectId == null) return null;
    try {
      return getOrdersForProject(projectId).firstWhere((o) => o.id == orderId);
    } catch (_) {
      return null;
    }
  }

  Future<String> uploadInvoiceImage(String projectId, String orderId, File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64String = base64Encode(bytes);
      final dataUrl = 'data:image/jpeg;base64,$base64String';
      
      final order = getOrderById(orderId);
      if (order != null) {
        final updatedUrls = List<String>.from(order.invoiceUrls)..add(dataUrl);
        await updateOrder(order.copyWith(invoiceUrls: updatedUrls));
      }
      
      return dataUrl;
    } catch (e) {
      debugPrint('Error uploading invoice image to Base64: $e');
      throw Exception('Không thể mã hóa ảnh hóa đơn: $e');
    }
  }

  Future<void> deleteInvoiceImage(String orderId, String invoiceUrl) async {
    try {
      final order = getOrderById(orderId);
      if (order != null && order.invoiceUrls.contains(invoiceUrl)) {
        final updatedUrls = List<String>.from(order.invoiceUrls)..remove(invoiceUrl);
        await updateOrder(order.copyWith(invoiceUrls: updatedUrls));
      }
    } catch (e) {
      debugPrint('Error deleting invoice image from Base64 array: $e');
      throw Exception('Lỗi khi xóa hóa đơn: $e');
    }
  }

  Future<void> deleteOrder(String orderId) async {
    String? projectId = getProjectIdForOrder(orderId);
    if (projectId == null) return;

    await db.deleteOrder(orderId);
    
    ordersMap[projectId]?.removeWhere((o) => o.id == orderId);
    itemsMap[projectId]?.removeWhere((i) => i.orderId == orderId);
    paymentsMap[projectId]?.removeWhere((p) => p.orderId == orderId);
    
    notifyListeners();
  }

  Future<void> recalculateOrderTotal(String projectId, String orderId) async {
    final itemsList = itemsMap[projectId]?.where((i) => i.orderId == orderId) ?? [];
    double goodsTotal = 0.0;
    for (var item in itemsList) {
      goodsTotal += item.totalPrice;
    }
    
    final order = getOrderById(orderId);
    if (order != null) {
      double newTotalAmount = order.calculateTotal(itemsList.toList());
      await updateOrder(order.copyWith(goodsTotal: goodsTotal, calculatedTotal: newTotalAmount));
    }
  }

  bool isOrderValidSpent(Order o) {
    return o.orderStatus == OrderStatus.completed;
  }

  bool isOrderProcessing(Order o) {
    return o.orderStatus == OrderStatus.notStarted ||
        o.orderStatus == OrderStatus.processing ||
        o.orderStatus == OrderStatus.shipping;
  }

  bool isOrderDisputed(Order o) {
    if (o.orderStatus == OrderStatus.failed ||
        o.orderStatus == OrderStatus.resolving) {
      return true;
    }
    if (o.paymentStatus == PaymentStatus.failed ||
        o.paymentStatus == PaymentStatus.resolving) {
      return true;
    }
    if (o.orderStatus == OrderStatus.cancelled &&
        o.paymentStatus == PaymentStatus.completed) {
      return true;
    }

    return false;
  }

  double getOrderAmountInDefaultCurrency(Order order) {
    final defaultCurrency = appConfig.currencyCode;
    if (order.currency == defaultCurrency) return order.totalAmount;
    final defaultRate = appConfig.getRate(defaultCurrency);
    final orderRate = order.exchangeRate <= 0 ? 1.0 : order.exchangeRate;
    return order.totalAmount * (defaultRate / orderRate);
  }

  int getOverBudgetProjectCount() {
    int count = 0;
    for (var project in projectsList) {
      var projectOrdersSpent = getOrdersForProject(
        project.id,
      ).where((o) => isOrderValidSpent(o));
      var projectOrdersProcessing = getOrdersForProject(
        project.id,
      ).where((o) => isOrderProcessing(o));
      var projectOrdersDisputed = getOrdersForProject(
        project.id,
      ).where((o) => isOrderDisputed(o));
      double spent = projectOrdersSpent.fold(
        0.0,
        (sum, order) => sum + getOrderAmountInDefaultCurrency(order),
      );
      double processing = projectOrdersProcessing.fold(
        0.0,
        (sum, order) => sum + getOrderAmountInDefaultCurrency(order),
      );
      double disputed = projectOrdersDisputed.fold(
        0.0,
        (sum, order) => sum + getOrderAmountInDefaultCurrency(order),
      );
      final defaultCurrency = appConfig.currencyCode;
      final defaultRate = appConfig.getRate(defaultCurrency);
      final projectRate = appConfig.getRate(project.currency);
      final projectBudgetInDefault = (project.currency == defaultCurrency)
          ? project.budget
          : project.budget * (defaultRate / projectRate);

      if ((spent + processing + disputed) > projectBudgetInDefault) {
        count++;
      }
    }
    return count;
  }


  double getProcessingAmount() {
    return orders
        .where((o) => isOrderProcessing(o))
        .fold(0.0, (sum, order) => sum + getOrderAmountInDefaultCurrency(order));
  }

  double getTotalSpent() {
    return orders
        .where((o) => isOrderValidSpent(o))
        .fold(0.0, (sum, order) => sum + getOrderAmountInDefaultCurrency(order));
  }

  double getDisputedAmount() {
    return orders
        .where((o) => isOrderDisputed(o))
        .fold(0.0, (sum, order) => sum + getOrderAmountInDefaultCurrency(order));
  }

  int getFailedOrdersCount() {
    return orders.where((o) => o.orderStatus == OrderStatus.failed).length;
  }

  List<Order> getFailedOrders() {
    return orders.where((o) => o.orderStatus == OrderStatus.failed).toList();
  }

  List<Order> getProcessingOrders() {
    return orders.where((o) => o.orderStatus == OrderStatus.processing || o.orderStatus == OrderStatus.shipping).toList();
  }

  // Removed pending orders logic since roles are removed

  int getOverdueOrdersCount() {
    return orders
        .where(
          (o) =>
              o.orderStatus != OrderStatus.completed &&
              o.orderStatus != OrderStatus.cancelled &&
              o.orderStatus != OrderStatus.failed &&
              o.orderDate.isBefore(
                DateTime.now().subtract(const Duration(days: 30)),
              ),
        )
        .length;
  }
}
