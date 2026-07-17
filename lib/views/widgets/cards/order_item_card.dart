import 'package:flutter/material.dart';
import '../../../models/project_models.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_localizations.dart';

class OrderItemCard extends StatelessWidget {
  final OrderItem item;
  final String orderCurrency;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectChanged;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const OrderItemCard({
    super.key,
    required this.item,
    required this.orderCurrency,
    this.isSelected = false,
    this.onSelectChanged,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onSelectChanged != null) ...[
            Checkbox(
              value: isSelected,
              onChanged: onSelectChanged,
              activeColor: Theme.of(context).colorScheme.primary,
              checkColor: Theme.of(context).scaffoldBackgroundColor,
              side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.variant != null && item.variant!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${AppLocalizations.tr('variant')}: ${item.variant}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  '${AppLocalizations.tr('quantity')}: ${item.quantity} ${item.unit}',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormat.formatWithCodeAndSymbol(
                    item.totalPrice, 
                    orderCurrency, 
                    AppFormat.getSymbol(orderCurrency)
                  ),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (onEdit != null || onDelete != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEdit != null)
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                    onPressed: onEdit,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(8),
                  ),
                if (onDelete != null)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: onDelete,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(8),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
