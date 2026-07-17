import '../models/project_models.dart';
import '../services/app_localizations.dart';

String projectStatusToString(ProjectStatus status) {
  switch (status) {
    case ProjectStatus.planned:
      return AppLocalizations.tr('project_status_planned');
    case ProjectStatus.inProgress:
      return AppLocalizations.tr('project_status_in_progress');
    case ProjectStatus.completed:
      return AppLocalizations.tr('project_status_completed');
    case ProjectStatus.cancelled:
      return AppLocalizations.tr('project_status_cancelled');
  }
}

String orderStatusToString(OrderStatus status) {
  switch (status) {
    case OrderStatus.notStarted:
      return AppLocalizations.tr('status_not_started');
    case OrderStatus.processing:
      return AppLocalizations.tr('status_processing');
    case OrderStatus.shipping:
      return AppLocalizations.tr('status_shipping');
    case OrderStatus.completed:
      return AppLocalizations.tr('status_completed');
    case OrderStatus.cancelled:
      return AppLocalizations.tr('status_cancelled');
    case OrderStatus.failed:
      return AppLocalizations.tr('status_failed');
    case OrderStatus.resolving:
      return AppLocalizations.tr('status_resolving');
  }
}

String paymentStatusToString(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.notStarted:
      return AppLocalizations.tr('status_not_started');
    case PaymentStatus.inProgress:
      return AppLocalizations.tr('status_processing');
    case PaymentStatus.completed:
      return AppLocalizations.tr('status_completed');
    case PaymentStatus.cancelled:
      return AppLocalizations.tr('status_cancelled');
    case PaymentStatus.failed:
      return AppLocalizations.tr('status_failed');
    case PaymentStatus.resolving:
      return AppLocalizations.tr('status_resolving');
  }
}

String paymentMethodToString(PaymentMethod method) {
  switch (method) {
    case PaymentMethod.bankTransfer:
      return AppLocalizations.tr('pay_method_bank_transfer');
    case PaymentMethod.cash:
      return AppLocalizations.tr('pay_method_cash');
    case PaymentMethod.eWallet:
      return AppLocalizations.tr('pay_method_e_wallet');
    case PaymentMethod.creditCard:
      return AppLocalizations.tr('pay_method_credit_card');
    case PaymentMethod.other:
      return AppLocalizations.tr('pay_method_other');
  }
}

List<OrderStatus> getValidNextOrderStatuses(OrderStatus current) {
  switch (current) {
    case OrderStatus.notStarted:
      return [OrderStatus.notStarted, OrderStatus.processing, OrderStatus.cancelled];
    case OrderStatus.processing:
      return [OrderStatus.processing, OrderStatus.shipping, OrderStatus.completed, OrderStatus.failed, OrderStatus.cancelled];
    case OrderStatus.shipping:
      return [OrderStatus.shipping, OrderStatus.completed, OrderStatus.failed, OrderStatus.cancelled];
    case OrderStatus.completed:
      return [OrderStatus.completed];
    case OrderStatus.cancelled:
      return [OrderStatus.cancelled];
    case OrderStatus.failed:
      return [OrderStatus.failed, OrderStatus.resolving];
    case OrderStatus.resolving:
      return [OrderStatus.resolving, OrderStatus.completed, OrderStatus.cancelled];
  }
}

List<PaymentStatus> getValidNextPaymentStatuses(PaymentStatus current, {OrderStatus? orderStatus}) {
  if (current == PaymentStatus.completed) {
    if (orderStatus == OrderStatus.cancelled || orderStatus == OrderStatus.failed) {
      return [PaymentStatus.completed, PaymentStatus.cancelled]; // Allow refund
    }
    return [PaymentStatus.completed];
  }
  
  switch (current) {
    case PaymentStatus.notStarted:
      return [PaymentStatus.notStarted, PaymentStatus.inProgress, PaymentStatus.completed, PaymentStatus.failed, PaymentStatus.cancelled];
    case PaymentStatus.inProgress:
      return [PaymentStatus.inProgress, PaymentStatus.completed, PaymentStatus.failed, PaymentStatus.cancelled];
    case PaymentStatus.failed:
      return [PaymentStatus.failed, PaymentStatus.resolving];
    case PaymentStatus.resolving:
      return [PaymentStatus.resolving, PaymentStatus.completed, PaymentStatus.cancelled];
    case PaymentStatus.completed:
    case PaymentStatus.cancelled:
      return [current];
  }
}
