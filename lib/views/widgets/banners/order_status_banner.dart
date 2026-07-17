import 'package:flutter/material.dart';
import '../../../models/project_models.dart';

class OrderStatusBanner extends StatelessWidget {
  final Order order;

  const OrderStatusBanner({super.key, required this.order});

  Widget _banner(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    double bgAlpha = Theme.of(context).brightness == Brightness.dark ? 0.2 : 0.1;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: bgAlpha),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: iconColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: iconColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isOrderCompleted = order.orderStatus == OrderStatus.completed;
    bool isPayCompleted = order.paymentStatus == PaymentStatus.completed;
    bool isOrderCancelled = order.orderStatus == OrderStatus.cancelled;
    bool isPayCancelled = order.paymentStatus == PaymentStatus.cancelled;
    bool isOrderFailed = order.orderStatus == OrderStatus.failed;
    bool isPayFailed = order.paymentStatus == PaymentStatus.failed;

    if (isOrderFailed && isPayFailed) {
      return _banner(
        context,
        color: const Color(0xFFFFEBEE),
        icon: Icons.warning_amber_rounded,
        iconColor: Theme.of(context).colorScheme.error,
        title: 'Sự cố kép (Nghi Scam)',
        subtitle: 'Đơn hàng và thanh toán đều thất bại. Cần tra soát gấp.',
      );
    } else if (isOrderFailed) {
      return _banner(
        context,
        color: const Color(0xFFFFEBEE),
        icon: Icons.error_outline,
        iconColor: Theme.of(context).colorScheme.error,
        title: 'Đơn hàng gặp sự cố',
        subtitle:
            'Lý do: ${order.failedReason ?? 'Không rõ'}. Cần xác minh bằng chứng.',
      );
    } else if (isPayFailed) {
      return _banner(
        context,
        color: const Color(0xFFFFEBEE),
        icon: Icons.money_off,
        iconColor: Theme.of(context).colorScheme.error,
        title: 'Thanh toán thất bại',
        subtitle:
            'Nhiệm vụ: ${order.resolutionTask ?? 'Liên hệ ngân hàng tra soát'}.',
      );
    }

    if (order.orderStatus == OrderStatus.resolving ||
        order.paymentStatus == PaymentStatus.resolving) {
      return _banner(
        context,
        color: const Color(0xFFFFF8E1),
        icon: Icons.support_agent,
        iconColor: const Color(0xFFFF9800),
        title: 'Đang xử lý sự cố',
        subtitle: 'Đơn hàng đang được tra soát và giải quyết.',
      );
    }

    if (isOrderCompleted &&
        (order.paymentStatus == PaymentStatus.inProgress ||
            order.paymentStatus == PaymentStatus.notStarted)) {
      return _banner(
        context,
        color: const Color(0xFFE8F5E9),
        icon: Icons.local_shipping,
        iconColor: Theme.of(context).colorScheme.primary,
        title: 'Chờ thanh toán sau giao hàng',
        subtitle: 'Đây là đơn COD. Nhớ cập nhật thanh toán sau khi hoàn tất.',
      );
    }
    if (isOrderCancelled &&
        (order.paymentStatus == PaymentStatus.inProgress ||
            order.paymentStatus == PaymentStatus.completed)) {
      return _banner(
        context,
        color: const Color(0xFFFFF8E1),
        icon: Icons.replay_circle_filled,
        iconColor: const Color(0xFFFF9800),
        title: 'Theo dõi hoàn tiền',
        subtitle:
            'Đơn đã huỷ nhưng tiền đang/đã thanh toán. Không đóng đơn cho tới khi tiền được hoàn.',
      );
    }

    if ((isOrderCancelled && !isPayCancelled) ||
        (!isOrderCancelled && isPayCancelled)) {
      if (order.paymentStatus != PaymentStatus.completed &&
          order.orderStatus != OrderStatus.completed) {
        return _banner(
          context,
          color: const Color(0xFFFFF8E1),
          icon: Icons.info_outline,
          iconColor: const Color(0xFFFFC107),
          title: 'Lệch trạng thái huỷ',
          subtitle:
              'Một trong hai đã huỷ. Hãy xác nhận huỷ/hoàn tất nốt bên còn lại để đóng đơn.',
        );
      }
    }

    if (isOrderCompleted && isPayCompleted) {
      return _banner(
        context,
        color: const Color(0xFFE8F5E9),
        icon: Icons.check_circle,
        iconColor: Theme.of(context).colorScheme.primary,
        title: 'Đơn hàng hoàn tất trọn vẹn',
        subtitle: 'Có cảnh báo nếu bạn cố tình thay đổi.',
      );
    }

    return const SizedBox.shrink();
  }
}
