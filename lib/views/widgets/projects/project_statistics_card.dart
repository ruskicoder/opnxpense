import 'package:flutter/material.dart';
import '../../../utils/app_format.dart';

class ProjectStatisticsCard extends StatelessWidget {
  final double totalSpent;
  final double processingAmount;
  final double disputedAmount;
  final double remainingBudget;
  final double progress;

  const ProjectStatisticsCard({
    super.key,
    required this.totalSpent,
    required this.processingAmount,
    required this.disputedAmount,
    required this.remainingBudget,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF11998E).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đã chi: ${AppFormat.currency(totalSpent)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Đang xử lý: ${AppFormat.currency(processingAmount)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                  if (disputedAmount > 0)
                    Text(
                      'Thất thoát: ${AppFormat.currency(disputedAmount)}',
                      style: const TextStyle(
                        color: Color(0xFFFFEBEE),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Còn: ${AppFormat.currency(remainingBudget)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
