import '../../utils/app_format.dart';
import '../../models/project_models.dart';
import '../../models/notification_models.dart';
import '../../utils/status_helpers.dart';
import '../project_controller_base.dart';
import '../../services/app_localizations.dart';

mixin PaymentMixin on ProjectControllerBase {
  List<Payment> getPaymentsForOrder(String orderId) {
    return payments.where((p) => p.orderId == orderId).toList();
  }

  Future<void> recalculateOrderPaymentStatus(
    String projectId,
    String orderId,
  ) async {
    final orderPayments = paymentsMap[projectId]?.where((p) => p.orderId == orderId) ?? [];
    double totalPaid = 0.0;
    bool hasCompleted = false;
    bool hasFailed = false;
    bool hasResolving = false;
    bool hasCancelled = false;
    bool hasInProgress = false;

    for (var payment in orderPayments) {
      if (payment.status == PaymentStatus.completed) {
        totalPaid += payment.amount;
        hasCompleted = true;
      } else if (payment.status == PaymentStatus.failed) {
        hasFailed = true;
      } else if (payment.status == PaymentStatus.resolving) {
        hasResolving = true;
      } else if (payment.status == PaymentStatus.cancelled) {
        hasCancelled = true;
      } else if (payment.status == PaymentStatus.inProgress) {
        hasInProgress = true;
      }
    }

    final order = ordersMap[projectId]?.firstWhere((o) => o.id == orderId);
    if (order == null) return;

    final double roundedPaid = AppFormat.roundMonetaryValue(totalPaid, order.currency);
    final double roundedOrderTotal = AppFormat.roundMonetaryValue(order.totalAmount, order.currency);

    PaymentStatus newStatus;
    if (hasCompleted && roundedPaid >= roundedOrderTotal) {
      newStatus = PaymentStatus.completed;
    } else if (hasFailed) {
      newStatus = PaymentStatus.failed;
    } else if (hasResolving) {
      newStatus = PaymentStatus.resolving;
    } else if (hasCancelled && roundedPaid == 0 && !hasInProgress) {
      newStatus = PaymentStatus.cancelled;
    } else if (roundedPaid > 0 || hasInProgress) {
      newStatus = PaymentStatus.inProgress;
    } else {
      newStatus = PaymentStatus.notStarted;
    }

    if (order.paymentStatus != newStatus) {
      await db.saveOrder(order.copyWith(paymentStatus: newStatus));
      final index = ordersMap[projectId]!.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        ordersMap[projectId]![index] = ordersMap[projectId]![index].copyWith(paymentStatus: newStatus);
      }
    }
  }

  Future<void> syncOrderPaymentStatuses() async {
    for (var order in orders) {
      String projectId = order.projectId;
      var orderPayments = payments.where((p) => p.orderId == order.id).toList();
      double totalPaid = 0.0;
      bool hasCompleted = false;
      bool hasFailed = false;
      bool hasResolving = false;
      bool hasCancelled = false;
      bool hasInProgress = false;

      for (var payment in orderPayments) {
        if (payment.status == PaymentStatus.completed) {
          totalPaid += payment.amount;
          hasCompleted = true;
        } else if (payment.status == PaymentStatus.failed) {
          hasFailed = true;
        } else if (payment.status == PaymentStatus.resolving) {
          hasResolving = true;
        } else if (payment.status == PaymentStatus.cancelled) {
          hasCancelled = true;
        } else if (payment.status == PaymentStatus.inProgress) {
          hasInProgress = true;
        }
      }

      final double roundedPaid = AppFormat.roundMonetaryValue(totalPaid, order.currency);
      final double roundedOrderTotal = AppFormat.roundMonetaryValue(order.totalAmount, order.currency);

      PaymentStatus newStatus;
      if (hasCompleted && roundedPaid >= roundedOrderTotal) {
        newStatus = PaymentStatus.completed;
      } else if (hasFailed) {
        newStatus = PaymentStatus.failed;
      } else if (hasResolving) {
        newStatus = PaymentStatus.resolving;
      } else if (hasCancelled && roundedPaid == 0 && !hasInProgress) {
        newStatus = PaymentStatus.cancelled;
      } else if (roundedPaid > 0 || hasInProgress) {
        newStatus = PaymentStatus.inProgress;
      } else {
        newStatus = PaymentStatus.notStarted;
      }

      if (order.paymentStatus != newStatus) {
        await db.saveOrder(order.copyWith(paymentStatus: newStatus));
        final index = ordersMap[projectId]?.indexWhere((o) => o.id == order.id) ?? -1;
        if (index != -1) {
          ordersMap[projectId]![index] = ordersMap[projectId]![index].copyWith(paymentStatus: newStatus);
        }
      }
    }
  }


  Future<void> addPayment(Payment payment) async {
    String? projectId = getProjectIdForOrder(payment.orderId);
    if (projectId == null) return;

    await db.savePayment(payment);

    if (paymentsMap[projectId] == null) {
      paymentsMap[projectId] = [];
    }
    paymentsMap[projectId]!.add(payment);

    await recalculateOrderPaymentStatus(projectId, payment.orderId);
    
    final order = ordersMap[projectId]?.firstWhere((o) => o.id == payment.orderId);
    final String formattedAmount = order != null 
        ? AppFormat.formatWithCodeAndSymbol(payment.amount, order.currency, AppFormat.getSymbol(order.currency))
        : AppFormat.currency(payment.amount);

    addNotification(AppNotification(
      userEmail: 'admin',
      title: AppLocalizations.tr('new_payment_noti_title'),
      body: AppLocalizations.tr('new_payment_noti_body').replaceAll('{amount}', formattedAmount),
      projectId: projectId,
    ));
    
    notifyListeners();
  }

  Future<void> updatePayment(Payment payment, {PaymentStatus? oldStatus}) async {
    String? projectId = getProjectIdForOrder(payment.orderId);
    if (projectId == null) return;

    await db.savePayment(payment);

    if (paymentsMap[projectId] != null) {
      final index = paymentsMap[projectId]!.indexWhere((p) => p.id == payment.id);
      if (index != -1) {
        paymentsMap[projectId]![index] = payment;
      }
    }

    await recalculateOrderPaymentStatus(projectId, payment.orderId);

    if (oldStatus != payment.status) {
      addNotification(AppNotification(
        userEmail: 'admin',
        title: AppLocalizations.tr('update_payment_noti_title'),
        body: AppLocalizations.tr('update_payment_noti_body').replaceAll('{status}', paymentStatusToString(payment.status)),
        projectId: projectId,
      ));
    }

    notifyListeners();
  }

  Future<void> deletePayment(String paymentId) async {
    try {
      var payment = payments.firstWhere((p) => p.id == paymentId);
      String? projectId = getProjectIdForOrder(payment.orderId);
      if (projectId == null) return;

      await db.deletePayment(paymentId);

      paymentsMap[projectId]?.removeWhere((p) => p.id == paymentId);

      await recalculateOrderPaymentStatus(projectId, payment.orderId);
      notifyListeners();
    } catch (_) {
      // Payment not found in local memory
    }
  }

  int getFailedPaymentsCount() {
    return payments.where((p) => p.status == PaymentStatus.failed).length;
  }
}
