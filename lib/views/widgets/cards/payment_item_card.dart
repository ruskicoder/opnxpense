import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/project_models.dart';
import '../../../utils/status_helpers.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_localizations.dart';

class PaymentItemCard extends StatelessWidget {
  final Payment p;
  final String orderCurrency;
  final VoidCallback? onTap;
  final List<PaymentStatus> validStatuses;
  final ValueChanged<PaymentStatus>? onStatusChanged;

  const PaymentItemCard({
    super.key, 
    required this.p, 
    required this.orderCurrency,
    this.onTap,
    this.validStatuses = const [],
    this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    Color statusColor = Theme.of(context).colorScheme.primary;
    if (p.status == PaymentStatus.failed) {
      statusColor = Theme.of(context).colorScheme.error;
    }
    if (p.status == PaymentStatus.inProgress) {
      statusColor = const Color(0xFFFFC107);
    }
    if (p.status == PaymentStatus.notStarted) {
      statusColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);
    }

    return InkWell(
      onTap: onTap,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${dateFormatter.format(p.transactionDate)} - ${paymentMethodToString(p.method)}',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                (validStatuses.length > 1 && onStatusChanged != null)
                  ? Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<PaymentStatus>(
                          value: p.status,
                          icon: Icon(Icons.arrow_drop_down, color: statusColor, size: 20),
                          dropdownColor: Theme.of(context).cardColor,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          items: validStatuses.map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(paymentStatusToString(s)),
                          )).toList(),
                          onChanged: (newStatus) {
                            if (newStatus != null && newStatus != p.status) {
                              onStatusChanged!(newStatus);
                            }
                          },
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        paymentStatusToString(p.status),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    p.note != null && p.note!.trim().isNotEmpty ? p.note! : AppLocalizations.tr(context, 'no_notes'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  AppFormat.formatWithCodeAndSymbol(
                    p.amount, 
                    orderCurrency, 
                    AppFormat.getSymbol(orderCurrency)
                  ),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
