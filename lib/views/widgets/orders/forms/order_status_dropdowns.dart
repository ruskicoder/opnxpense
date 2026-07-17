import 'package:flutter/material.dart';
import '../../../../models/project_models.dart';
import '../../../../utils/status_helpers.dart';

class OrderStatusDropdowns extends StatelessWidget {
  final Order order;
  final OrderStatus currentStatus;
  final ValueChanged<OrderStatus> onStatusChanged;
  final TextEditingController failedReasonController;
  final TextEditingController resolutionTaskController;
  final bool isScam;
  final ValueChanged<bool> onScamChanged;

  const OrderStatusDropdowns({
    super.key,
    required this.order,
    required this.currentStatus,
    required this.onStatusChanged,
    required this.failedReasonController,
    required this.resolutionTaskController,
    required this.isScam,
    required this.onScamChanged,
  });

  @override
  Widget build(BuildContext context) {
    final bool showFailureFields = currentStatus == OrderStatus.failed ||
        currentStatus == OrderStatus.resolving ||
        order.orderStatus == OrderStatus.failed ||
        order.orderStatus == OrderStatus.resolving;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<OrderStatus>(
          value: currentStatus,
          dropdownColor: Theme.of(context).cardColor,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            labelText: 'Trạng thái Đơn hàng',
            labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
            filled: true,
            fillColor: Theme.of(context).dividerColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
            ),
          ),
          items: getValidNextOrderStatuses(order.orderStatus)
              .map(
                (s) => DropdownMenuItem(
                  value: s,
                  child: Text(orderStatusToString(s)),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) {
              onStatusChanged(val);
            }
          },
        ),
        if (showFailureFields) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: failedReasonController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              labelText: 'Lý do thất bại (bắt buộc)',
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).dividerColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.error, width: 1.5),
              ),
            ),
            validator: (value) {
              if (showFailureFields) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập lý do thất bại';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: resolutionTaskController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              labelText: 'Cách xử lý sự cố (bắt buộc khi Hoàn tất/Hủy)',
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).dividerColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.error, width: 1.5),
              ),
            ),
            validator: (value) {
              if (showFailureFields) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập cách xử lý sự cố';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: Text(
              'Nghi ngờ Scam',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            value: isScam,
            activeTrackColor: Theme.of(context).colorScheme.error.withValues(alpha: 0.5),
            activeColor: Theme.of(context).colorScheme.error,
            onChanged: onScamChanged,
          ),
        ],
      ],
    );
  }
}
