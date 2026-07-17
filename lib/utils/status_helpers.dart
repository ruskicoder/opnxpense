import '../models/project_models.dart';

String orderStatusToString(OrderStatus status) {
  switch (status) {
    case OrderStatus.notStarted:
      return 'Chưa bắt đầu';
    case OrderStatus.processing:
      return 'Đang xử lý';
    case OrderStatus.shipping:
      return 'Đang giao hàng';
    case OrderStatus.completed:
      return 'Hoàn tất';
    case OrderStatus.cancelled:
      return 'Đã hủy';
    case OrderStatus.failed:
      return 'Thất bại';
    case OrderStatus.resolving:
      return 'Đang xử lý sự cố';
  }
}

String paymentStatusToString(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.notStarted:
      return 'Chưa bắt đầu';
    case PaymentStatus.inProgress:
      return 'Đang xử lý';
    case PaymentStatus.completed:
      return 'Hoàn tất';
    case PaymentStatus.cancelled:
      return 'Đã hủy';
    case PaymentStatus.failed:
      return 'Thất bại';
    case PaymentStatus.resolving:
      return 'Đang xử lý sự cố';
  }
}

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
