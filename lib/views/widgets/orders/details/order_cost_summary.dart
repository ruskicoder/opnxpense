import 'package:flutter/material.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/app_format.dart';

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
                  const Text('Vật tư lẻ (chưa gộp)', style: TextStyle(fontSize: 14)),
                  Text(AppFormat.currency(ungroupedSum), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          // Display each group subtotal
          ...groupDetails.map((g) => Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tổng nhóm: ${g['name']}', style: const TextStyle(fontSize: 14)),
                    Text(AppFormat.currency(g['total']), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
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
                const Text('Tổng phụ đơn hàng', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text(AppFormat.currency(baseTotal), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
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
                const Text('Thành tiền sản phẩm', style: TextStyle(fontSize: 14)),
                Text(AppFormat.currency(order.goodsTotal), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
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
                  Text(
                    '${expense.name} ${expense.isPercentage ? '(${expense.value}%)' : ''}',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 13),
                  ),
                  Text(
                    '$prefix${AppFormat.currency(displayVal)}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
              const Text('Tổng tiền', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(
                AppFormat.currency(order.totalAmount),
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
