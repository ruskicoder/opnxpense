import 'package:flutter/material.dart';
import '../../../../models/project_models.dart';
import '../../screens/orders/order_detail_screen.dart';
import '../../../../services/app_localizations.dart';

class DashboardStatusRow extends StatelessWidget {
  final int activeProjects;
  final List<Order> failedOrders;
  final List<Order> processingOrders;

  const DashboardStatusRow({
    super.key,
    required this.activeProjects,
    required this.failedOrders,
    required this.processingOrders,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(context, 
                icon: Icons.rocket_launch_rounded,
                iconColor: Theme.of(context).colorScheme.primary,
                iconBgColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                title: AppLocalizations.tr('running_projects'),
                value: '$activeProjects',
                onTap: null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(context, 
                icon: Icons.autorenew_rounded,
                iconColor: const Color(0xFF4D96FF),
                iconBgColor: const Color(0xFF4D96FF).withValues(alpha: 0.1),
                title: AppLocalizations.tr('orders_processing'),
                value: '${processingOrders.length}',
                onTap: processingOrders.isNotEmpty
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderDetailScreen(orderId: processingOrders.first.id),
                          ),
                        );
                      }
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (failedOrders.isNotEmpty)
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderDetailScreen(orderId: failedOrders.first.id),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Theme.of(context).colorScheme.error, Theme.of(context).colorScheme.error],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.error_outline_rounded, color: Theme.of(context).colorScheme.onSurface, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.tr('failed_orders_count').replaceAll('{count}', failedOrders.length.toString()),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.tr('failed_orders_desc'),
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: Theme.of(context).colorScheme.onSurface, size: 16),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMetricCard(BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).dividerColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5), fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
