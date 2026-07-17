import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/status_helpers.dart';

class OrderDetailStatusCards extends StatelessWidget {
  final Order order;
  final List<Payment> payments;
  final dateFormatter = DateFormat('dd/MM/yyyy');

  OrderDetailStatusCards({
    super.key,
    required this.order,
    required this.payments,
  });

  @override
  Widget build(BuildContext context) {
    double bgAlpha = Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.15;

    Color payTextColor = Theme.of(context).colorScheme.primary;
    Color payBgColor = payTextColor.withValues(alpha: bgAlpha);
    String payText = 'Hoàn tất';
    if (order.paymentStatus == PaymentStatus.failed) {
      payTextColor = Theme.of(context).colorScheme.error;
      payBgColor = payTextColor.withValues(alpha: bgAlpha);
      payText = 'Thất bại';
    } else if (order.paymentStatus == PaymentStatus.resolving) {
      payTextColor = const Color(0xFFFF9800);
      payBgColor = payTextColor.withValues(alpha: bgAlpha);
      payText = 'Đang xử lý SC';
    } else if (order.paymentStatus == PaymentStatus.cancelled) {
      payTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      payBgColor = payTextColor.withValues(alpha: bgAlpha);
      payText = 'Đã huỷ';
    } else if (order.paymentStatus == PaymentStatus.inProgress) {
      payTextColor = const Color(0xFFFFC107);
      payBgColor = payTextColor.withValues(alpha: bgAlpha);
      payText = 'Đang xử lý';
    } else if (order.paymentStatus == PaymentStatus.notStarted) {
      payTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      payBgColor = payTextColor.withValues(alpha: bgAlpha);
      payText = 'Chưa bắt đầu';
    }

    Color orderTextColor = Theme.of(context).colorScheme.primary;
    Color orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
    String orderText = 'Đơn hàng: Hoàn tất';
    if (order.orderStatus == OrderStatus.failed) {
      orderTextColor = Theme.of(context).colorScheme.error;
      orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
      orderText = 'Đơn hàng: Thất bại';
    } else if (order.orderStatus == OrderStatus.resolving) {
      orderTextColor = const Color(0xFFFF9800);
      orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
      orderText = 'Đơn hàng: Đang xử lý sự cố';
    } else if (order.orderStatus == OrderStatus.cancelled) {
      orderTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
      orderText = 'Đơn hàng: Đã huỷ';
    } else if (order.orderStatus == OrderStatus.shipping) {
      orderTextColor = const Color(0xFF2196F3);
      orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
      orderText = 'Đơn hàng: Đang giao hàng';
    } else if (order.orderStatus == OrderStatus.processing) {
      orderTextColor = const Color(0xFFFFC107);
      orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
      orderText = 'Đơn hàng: Đang xử lý';
    } else if (order.orderStatus == OrderStatus.notStarted) {
      orderTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      orderBgColor = orderTextColor.withValues(alpha: bgAlpha);
      orderText = 'Đơn hàng: Chưa bắt đầu';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: payBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    payText,
                    style: TextStyle(
                      color: payTextColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: orderBgColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    orderText,
                    style: TextStyle(
                      color: orderTextColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetaRow(
                  context,
                  Icons.person_outline,
                  order.creatorName ?? 'Người dùng',
                ),
              ),
              Expanded(
                child: _buildMetaRow(
                  context,
                  Icons.calendar_today_outlined,
                  dateFormatter.format(order.orderDate),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetaRow(
                  context,
                  Icons.account_balance_wallet_outlined,
                  payments.isNotEmpty
                      ? paymentMethodToString(payments.first.method)
                      : 'Chưa có',
                ),
              ),
              Expanded(
                child: _buildMetaRow(
                  context,
                  Icons.local_offer_outlined,
                  order.goodsType,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text, 
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
