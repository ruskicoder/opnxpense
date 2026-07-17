import 'package:flutter/material.dart';
import '../../../../models/project_models.dart';
import '../../../screens/orders/create_item_screen.dart';
import '../../../screens/orders/create_payment_screen.dart';
import '../../../screens/orders/edit_order_screen.dart';
import '../../../../services/app_localizations.dart';

class OrderActionModal {
  static void show(BuildContext context, Order order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  AppLocalizations.tr(context, 'options'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              if (order.orderStatus == OrderStatus.notStarted || order.orderStatus == OrderStatus.processing)
                ListTile(
                  leading: Icon(
                    Icons.add_shopping_cart,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    AppLocalizations.tr(context, 'add_item_title'),
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => CreateItemScreen(orderId: order.id, projectId: order.projectId),
                    );
                  },
                ),
              ListTile(
                leading: Icon(Icons.payment, color: Theme.of(context).colorScheme.primary),
                title: Text(
                  AppLocalizations.tr(context, 'pay_btn'),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(context);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => CreatePaymentScreen(orderId: order.id),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.edit, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                title: Text(
                  AppLocalizations.tr(context, 'edit_order'),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(context);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => EditOrderScreen(orderId: order.id),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
