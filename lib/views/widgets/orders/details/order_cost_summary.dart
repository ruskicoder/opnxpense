import 'package:flutter/material.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/app_format.dart';
import '../../../../services/app_localizations.dart';

class OrderCostSummary extends StatelessWidget {
  final Order order;

  const OrderCostSummary({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final itemsList = projectController.itemsMap[order.projectId]?.where((i) => i.orderId == order.id).toList() ?? [];

    double ungroupedSum = 0.0;
    for (var item in itemsList) {
      bool inGroup = order.groups.any((g) => g.itemIds.contains(item.id));
      if (!inGroup) ungroupedSum += item.totalPrice;
    }

    double groupsSum = 0.0;
    List<Map<String, dynamic>> groupDetails = [];
    for (var group in order.groups) {
      double groupSubtotal = 0.0;
      for (var itemId in group.itemIds) {
        final item = itemsList.where((i) => i.id == itemId).firstOrNull;
        if (item != null) groupSubtotal += item.totalPrice;
      }
      double groupTotal = group.calculateGroupTotal(groupSubtotal);
      groupsSum += groupTotal;
      groupDetails.add({
        'name': group.name,
        'total': groupTotal,
      });
    }

    double baseTotal = ungroupedSum + groupsSum;
    double runningTotal = baseTotal;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Display ungrouped items subtotal
          if (ungroupedSum > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.tr('ungrouped_items'),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      AppFormat.formatWithCodeAndSymbol(ungroupedSum, order.currency, AppFormat.getSymbol(order.currency)),
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          // Display each group subtotal
          ...groupDetails.map((g) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${AppLocalizations.tr('group_total')}: ${g['name']}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        AppFormat.formatWithCodeAndSymbol(g['total'], order.currency, AppFormat.getSymbol(order.currency)),
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              )),
          // Display base subtotal
          if (order.groups.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Divider(color: Theme.of(context).dividerColor),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.tr('subtotal'),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppFormat.formatWithCodeAndSymbol(baseTotal, order.currency, AppFormat.getSymbol(order.currency)),
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Divider(color: Theme.of(context).dividerColor),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    AppLocalizations.tr('goods_total'),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppFormat.formatWithCodeAndSymbol(order.goodsTotal, order.currency, AppFormat.getSymbol(order.currency)),
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
          // Display order expenses
          ...order.expenses.map((expense) {
            double expValue = expense.evaluate(runningTotal);
            runningTotal += expValue;

            // Prevent -0 đ display
            double displayVal = expValue.abs() < 0.01 ? 0.0 : expValue;
            String prefix = displayVal > 0 ? '+' : '';

            return Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${expense.name} ${expense.isPercentage ? '(${expense.value}%)' : ''}',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '$prefix${AppFormat.formatWithCodeAndSymbol(displayVal, order.currency, AppFormat.getSymbol(order.currency))}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          }),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Divider(color: Theme.of(context).dividerColor, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.tr('grand_total'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppFormat.formatDual(order.totalAmount, order.currency, order.exchangeRate),
                  textAlign: TextAlign.end,
                  style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
