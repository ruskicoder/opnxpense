import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../models/project_models.dart';
import '../../screens/orders/order_detail_screen.dart';
import '../../widgets/orders/modals/order_action_modal.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_localizations.dart';
import '../../../utils/status_helpers.dart';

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
    String payText = paymentStatusToString(order.paymentStatus);
    if (order.paymentStatus == PaymentStatus.failed) {
      payBgColor = const Color(0xFFFFEBEE).withValues(alpha: 0.1);
      payTextColor = Theme.of(context).colorScheme.error;
    } else if (order.paymentStatus == PaymentStatus.resolving) {
      payBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      payTextColor = const Color(0xFFFF9800);
    } else if (order.paymentStatus == PaymentStatus.cancelled) {
      payBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      payTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
    } else if (order.paymentStatus == PaymentStatus.inProgress) {
      payBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      payTextColor = const Color(0xFFFFC107);
    } else if (order.paymentStatus == PaymentStatus.notStarted) {
      payBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      payTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
    }

    Color orderBgColor = const Color(0xFFE8F5E9).withValues(alpha: 0.1);
    Color orderTextColor = Theme.of(context).colorScheme.primary;
    String orderText = orderStatusToString(order.orderStatus);
    if (order.orderStatus == OrderStatus.failed) {
      orderBgColor = const Color(0xFFFFEBEE).withValues(alpha: 0.1);
      orderTextColor = Theme.of(context).colorScheme.error;
    } else if (order.orderStatus == OrderStatus.resolving) {
      orderBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      orderTextColor = const Color(0xFFFF9800);
    } else if (order.orderStatus == OrderStatus.cancelled) {
      orderBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      orderTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
    } else if (order.orderStatus == OrderStatus.processing ||
        order.orderStatus == OrderStatus.shipping) {
      orderBgColor = const Color(0xFFFFF8E1).withValues(alpha: 0.1);
      orderTextColor = const Color(0xFFFFC107);
    } else if (order.orderStatus == OrderStatus.notStarted) {
      orderBgColor = const Color(0xFFE0E0E0).withValues(alpha: 0.1);
      orderTextColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? [
            Colors.white.withValues(alpha: 0.07),
            Colors.white.withValues(alpha: 0.02),
          ]
        : [
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.55),
          ];

    final borderGlow = Border.all(
      color: isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.5),
      width: 1.2,
    );

    final itemsText = AppLocalizations.tr(context, 'items_count_label')
        .replaceAll('{count}', itemCount.toString());

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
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
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
                borderRadius: BorderRadius.circular(16),
                border: borderGlow,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  )
                ],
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
                              '${order.supplier} · $itemsText',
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
                      Flexible(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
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
                                  AppLocalizations.tr(context, 'pay_status_prefix').replaceAll('{}', payText),
                                  style: TextStyle(color: payTextColor, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          AppFormat.formatDual(order.totalAmount, order.currency, order.exchangeRate),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
