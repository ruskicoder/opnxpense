import 'package:flutter/material.dart';
import '../../../models/project_models.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../../utils/currency_formatter.dart';

class CreateProjectBudgetInputCard extends StatelessWidget {
  final TextEditingController budgetController;
  final ProjectStatus status;
  final ValueChanged<ProjectStatus?> onStatusChanged;
  final DateTime startDate;
  final VoidCallback onStartDateTap;
  final DateTime endDate;
  final VoidCallback onEndDateTap;

  const CreateProjectBudgetInputCard({
    super.key,
    required this.budgetController,
    required this.status,
    required this.onStatusChanged,
    required this.startDate,
    required this.onStartDateTap,
    required this.endDate,
    required this.onEndDateTap,
  });

  String _statusToString(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.planned:
        return 'Kế hoạch';
      case ProjectStatus.inProgress:
        return 'Hoạt động';
      case ProjectStatus.completed:
        return 'Hoàn thành';
      case ProjectStatus.cancelled:
        return 'Đã hủy';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      title: 'Ngân sách & Thời gian',
      icon: Icons.account_balance_wallet_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: budgetController,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: InputDecoration(
                    labelText: 'Ngân sách',
                    labelStyle: TextStyle(
                      color: (Theme.of(context).textTheme.bodyMedium?.color ??
                              Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                    ),
                    filled: true,
                    fillColor: Theme.of(context).scaffoldBackgroundColor,
                    suffixText: 'VNĐ',
                    suffixStyle: TextStyle(
                      color: (Theme.of(context).textTheme.bodyMedium?.color ??
                              Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                      fontWeight: FontWeight.bold,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [CurrencyInputFormatter()],
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Nhập ngân sách';
                    double? budget = CurrencyInputFormatter.extractDouble(val);
                    if (budget <= 0) return 'Ngân sách phải > 0';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ProjectStatus>(
            value: status,
            dropdownColor: Theme.of(context).cardColor,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              labelText: 'Trạng thái',
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            items: ProjectStatus.values
                .map(
                  (s) => DropdownMenuItem(
                    value: s,
                    child: Text(_statusToString(s)),
                  ),
                )
                .toList(),
            onChanged: onStatusChanged,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onStartDateTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ngày bắt đầu',
                          style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${startDate.day}/${startDate.month}/${startDate.year}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: onEndDateTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ngày kết thúc',
                          style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${endDate.day}/${endDate.month}/${endDate.year}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
