import 'package:flutter/material.dart';
import '../../../models/project_models.dart';
import '../../screens/orders/order_detail_screen.dart';
import '../../widgets/orders/modals/order_action_modal.dart';
import '../../../utils/app_format.dart';

class OrderListCard extends StatelessWidget {
  final Order order;
  final int itemCount;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectChanged;
  final VoidCallback? onDelete;

  const OrderListCard({
    super.key,
    required this.order,
    required this.itemCount,
    this.isSelected = false,
    this.onSelectChanged,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    

    Color payBgColor = const Color(0xFFE8F5E9).withValues(alpha: 0.1);
    Color payTextColor = Theme.of(context).colorScheme.primary;
    String payText = 'Hoàn tất';
    if (order.paymentStatus == PaymentStatus.failed) {
      payBgColor = const Color(0xFFFFEBEE).withValues(alpha: 0.1);
      payTextColor = Theme.of(context).colorScheme.error;
      payText = 'Thất bại';
    } else if (order.paymentStatus == PaymentStatus.resolving) {
      payBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      payTextColor = const Color(0xFFFF9800);
      payText = 'Đang xử lý SC';
    } else if (order.paymentStatus == PaymentStatus.cancelled) {
      payBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      payTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      payText = 'Đã huỷ';
    } else if (order.paymentStatus == PaymentStatus.inProgress) {
      payBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      payTextColor = const Color(0xFFFFC107);
      payText = 'Đang xử lý';
    } else if (order.paymentStatus == PaymentStatus.notStarted) {
      payBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      payTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      payText = 'Chưa BĐ';
    }

    Color orderBgColor = const Color(0xFFE8F5E9).withValues(alpha: 0.1);
    Color orderTextColor = Theme.of(context).colorScheme.primary;
    String orderText = 'Hoàn tất';
    if (order.orderStatus == OrderStatus.failed) {
      orderBgColor = const Color(0xFFFFEBEE).withValues(alpha: 0.1);
      orderTextColor = Theme.of(context).colorScheme.error;
      orderText = 'Thất bại';
    } else if (order.orderStatus == OrderStatus.resolving) {
      orderBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      orderTextColor = const Color(0xFFFF9800);
      orderText = 'Đang xử lý SC';
    } else if (order.orderStatus == OrderStatus.cancelled) {
      orderBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      orderTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      orderText = 'Đã huỷ';
    } else if (order.orderStatus == OrderStatus.processing ||
        order.orderStatus == OrderStatus.shipping) {
      orderBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      orderTextColor = const Color(0xFFFFC107);
      orderText = 'Đang xử lý';
    } else if (order.orderStatus == OrderStatus.notStarted) {
      orderBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      orderTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
      orderText = 'Chưa BĐ';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailScreen(orderId: order.id),
            ),
          );
        },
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.receipt_long, color: Theme.of(context).colorScheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.name,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.supplier} · $itemCount SP',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (order.orderStatus == OrderStatus.notStarted && order.paymentStatus == PaymentStatus.notStarted) ...[
                        GestureDetector(
                          onTap: () {
                            OrderActionModal.show(context, order);
                          },
                          child: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), size: 20),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: onDelete,
                          child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error, size: 20),
                        ),
                      ],

                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: orderBgColor, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          orderText,
                          style: TextStyle(color: orderTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: payBgColor, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          'TT: $payText',
                          style: TextStyle(color: payTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    AppFormat.currency(order.totalAmount),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
