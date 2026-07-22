import 'package:flutter/material.dart';
import '../../../../models/project_models.dart';
import '../../screens/orders/order_detail_screen.dart';
import '../../../../services/app_localizations.dart';

class AnalyticsFailedOrders extends StatelessWidget {
  final List<Order> failedOrders;

  const AnalyticsFailedOrders({super.key, required this.failedOrders});

  @override
  Widget build(BuildContext context) {
    if (failedOrders.isEmpty) return const SizedBox.shrink();

    final urgentText = AppLocalizations.tr('urgent_failed_orders_count')
        .replaceAll('{count}', failedOrders.length.toString());
    final detailText = AppLocalizations.tr('failed_order_detail_sub')
        .replaceAll('{name}', failedOrders.first.name)
        .replaceAll('{supplier}', failedOrders.first.supplier);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: failedOrders.first.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Theme.of(context).colorScheme.error,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    urgentText,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                detailText,
                style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
