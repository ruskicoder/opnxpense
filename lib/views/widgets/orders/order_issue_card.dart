import 'package:flutter/material.dart';
import '../../../../models/project_models.dart';
import '../../../../services/app_localizations.dart';
import '../../../../utils/status_helpers.dart';

class OrderIssueCard extends StatefulWidget {
  final Order order;
  final void Function(String reason, String task, OrderStatus status)? onResolve;

  const OrderIssueCard({super.key, required this.order, this.onResolve});

  @override
  State<OrderIssueCard> createState() => _OrderIssueCardState();
}

class _OrderIssueCardState extends State<OrderIssueCard> {
  late TextEditingController _reasonController;
  late TextEditingController _taskController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController(text: widget.order.failedReason);
    _taskController = TextEditingController(text: widget.order.resolutionTask);
  }
  
  @override
  void didUpdateWidget(OrderIssueCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.id != widget.order.id) {
      _reasonController.text = widget.order.failedReason ?? '';
      _taskController.text = widget.order.resolutionTask ?? '';
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _taskController.dispose();
    super.dispose();
  }

  void _submit(OrderStatus newStatus) {
    if (_formKey.currentState!.validate()) {
      widget.onResolve?.call(
        _reasonController.text.trim(),
        _taskController.text.trim(),
        newStatus,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = widget.order.orderStatus == OrderStatus.resolving || 
                               widget.order.orderStatus == OrderStatus.failed;

    if (!isInteractive) {
      if ((widget.order.failedReason == null || widget.order.failedReason!.isEmpty) &&
          (widget.order.resolutionTask == null || widget.order.resolutionTask!.isEmpty)) {
        return const SizedBox.shrink();
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 24.0),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEBEE).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.order.failedReason != null &&
                  widget.order.failedReason!.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Theme.of(context).colorScheme.error,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.tr(context, 'failed_reason_title'),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.order.failedReason!,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                ),
                if (widget.order.resolutionTask != null &&
                    widget.order.resolutionTask!.isNotEmpty)
                  const SizedBox(height: 16),
              ],
              if (widget.order.resolutionTask != null &&
                  widget.order.resolutionTask!.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(
                      Icons.engineering_outlined,
                      color: Color(0xFFFF9800),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.tr(context, 'resolution_title'),
                      style: const TextStyle(
                        color: Color(0xFFFF9800),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  widget.order.resolutionTask!,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE).withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5)),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Theme.of(context).colorScheme.error,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.tr(context, 'report_issue_title'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _reasonController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  labelText: AppLocalizations.tr(context, 'failed_reason_label'),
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
                  if (value == null || value.trim().isEmpty) {
                    return AppLocalizations.tr(context, 'failed_reason_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _taskController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  labelText: AppLocalizations.tr(context, 'resolution_task_label'),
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
                  if (value == null || value.trim().isEmpty) {
                    return AppLocalizations.tr(context, 'resolution_task_required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _submit(OrderStatus.cancelled),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).dividerColor,
                        foregroundColor: Theme.of(context).colorScheme.error,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Theme.of(context).colorScheme.error.withValues(alpha: 0.5)),
                        ),
                      ),
                      child: Text(orderStatusToString(OrderStatus.cancelled), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _submit(OrderStatus.completed),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(orderStatusToString(OrderStatus.completed), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
