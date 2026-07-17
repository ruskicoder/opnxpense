import 'package:flutter/material.dart';
import '../../../../models/project_models.dart';
import '../../cards/payment_item_card.dart';
import '../../../../utils/status_helpers.dart';
import '../../../../main.dart';
import '../../banners/snackbar_banner.dart';
import '../../../../services/app_localizations.dart';

class OrderPaymentHistory extends StatelessWidget {
  final List<Payment> payments;
  final Order order;
  final String role;
  final Function(Payment) onPaymentTap;

  const OrderPaymentHistory({
    super.key,
    required this.payments,
    required this.order,
    required this.role,
    required this.onPaymentTap,
  });

  @override
  Widget build(BuildContext context) {
    if (payments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.tr('payment_history'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: payments.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final p = payments[index];
            List<PaymentStatus> allowedStatuses = (role == 'owner' || role == 'admin') 
                ? getValidNextPaymentStatuses(p.status, orderStatus: order.orderStatus)
                : [];

            return PaymentItemCard(
              p: p,
              orderCurrency: order.currency,
              validStatuses: allowedStatuses,
              onStatusChanged: (newStatus) async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(AppLocalizations.tr('payment_status_confirm_title')),
                    content: Text(
                      '${AppLocalizations.tr('payment_status_confirm_body')} ("${paymentStatusToString(newStatus)}")?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(AppLocalizations.tr('cancel'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(AppLocalizations.tr('agree'), style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                      ),
                    ],
                  ),
                );
                
                if (confirm == true) {
                  final oldStatus = p.status;
                  final updatedP = p.copyWith(status: newStatus);
                  await projectController.updatePayment(updatedP, oldStatus: oldStatus);
                  if (context.mounted) {
                    TopBanner.show(context, AppLocalizations.tr('update_status_success'));
                  }
                }
              },
              onTap: () => onPaymentTap(p),
            );
          },
        ),
      ],
    );
  }
}
