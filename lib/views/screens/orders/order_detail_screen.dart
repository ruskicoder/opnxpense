import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../services/app_localizations.dart';
import '../../widgets/banners/order_status_banner.dart';
import '../../widgets/banners/snackbar_banner.dart';
import 'create_payment_screen.dart';
import '../../../utils/status_helpers.dart';
import '../../widgets/orders/order_issue_card.dart';

import '../../widgets/orders/details/order_detail_header.dart';
import '../../widgets/orders/details/order_cost_summary.dart';
import '../../widgets/orders/details/order_items_list.dart';
import '../../widgets/orders/details/expense_management_panel.dart';
import '../../widgets/orders/details/order_payment_history.dart';
import '../../widgets/orders/details/order_invoice_section.dart';
import '../../widgets/orders/modals/order_action_modal.dart';
import 'payment_detail_screen.dart';
import '../../widgets/navigation/breadcrumb.dart';
import '../../widgets/orders/details/order_detail_status_cards.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final dateFormatter = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    projectController.addListener(_updateUI);
  }

  @override
  void dispose() {
    projectController.removeListener(_updateUI);
    super.dispose();
  }

  void _updateUI() {
    if (mounted) setState(() {});
  }

  void _showStatusConfirmDialog(Order order, OrderStatus newStatus) {
    if (newStatus == OrderStatus.completed && order.paymentStatus != PaymentStatus.completed) {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: Text(AppLocalizations.tr('warning')),
        content: Text(AppLocalizations.tr('incomplete_payment_warn')),
        actions: [
           TextButton(onPressed: () => Navigator.pop(c), child: Text(AppLocalizations.tr('cancel'))),
           TextButton(onPressed: () { Navigator.pop(c); _updateStatus(order, newStatus); }, child: Text(AppLocalizations.tr('agree'))),
        ]
      ));
    } else if (newStatus == OrderStatus.cancelled && order.paymentStatus != PaymentStatus.notStarted && order.paymentStatus != PaymentStatus.cancelled) {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: Text(AppLocalizations.tr('warning')),
        content: Text(AppLocalizations.tr('cancel_order_refund_prompt')),
        actions: [
           TextButton(onPressed: () { Navigator.pop(c); _updateStatus(order, newStatus); }, child: Text(AppLocalizations.tr('no'))),
           TextButton(onPressed: () { 
             Navigator.pop(c); 
             _updateStatus(order, newStatus); 
             Navigator.push(context, MaterialPageRoute(builder: (_) => CreatePaymentScreen(orderId: order.id)));
           }, child: Text(AppLocalizations.tr('yes_refund'))),
        ]
      ));
    } else {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: Text(AppLocalizations.tr('confirm')),
        content: Text('${AppLocalizations.tr('order_status_update_confirm')} (${orderStatusToString(newStatus)})?'),
        actions: [
           TextButton(onPressed: () => Navigator.pop(c), child: Text(AppLocalizations.tr('cancel'))),
           TextButton(onPressed: () { Navigator.pop(c); _updateStatus(order, newStatus); }, child: Text(AppLocalizations.tr('agree'))),
        ]
      ));
    }
  }

  void _updateStatusDirect(Order updatedOrder, OrderStatus oldStatus) async {
    await projectController.updateOrder(updatedOrder, oldStatus: oldStatus);
    if (mounted) {
      TopBanner.show(
        context,
        AppLocalizations.tr('update_status_success'),
        actionLabel: AppLocalizations.tr('undo'),
        onAction: () async {
          final latestIndex = projectController.orders.indexWhere((o) => o.id == updatedOrder.id);
          if (latestIndex != -1) {
            final latestOrder = projectController.orders[latestIndex];
            latestOrder.orderStatus = oldStatus;
            await projectController.updateOrder(latestOrder);
          }
        }
      );
    }
  }

  void _updateStatus(Order order, OrderStatus newStatus) async {
    final oldStatus = order.orderStatus;
    order.orderStatus = newStatus;
    await projectController.updateOrder(order, oldStatus: oldStatus);
    if (mounted) {
      TopBanner.show(
        context,
        AppLocalizations.tr('update_status_success'),
        actionLabel: AppLocalizations.tr('undo'),
        onAction: () async {
          final latestIndex = projectController.orders.indexWhere((o) => o.id == order.id);
          if (latestIndex != -1) {
            final latestOrder = projectController.orders[latestIndex];
            latestOrder.orderStatus = oldStatus;
            await projectController.updateOrder(latestOrder);
          }
        }
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    final orderIndex = projectController.orders.indexWhere(
      (o) => o.id == widget.orderId,
    );
    if (orderIndex == -1) {
      return Scaffold(
        backgroundColor: Colors.black87,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(AppLocalizations.tr('error')),
        ),
        body: Center(
          child: Text(
            AppLocalizations.tr('no_orders_found_err'),
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      );
    }

    final order = projectController.orders[orderIndex];
    final items = projectController.getItemsForOrder(order.id);
    final payments = projectController.getPaymentsForOrder(order.id);



    final role = 'owner';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            OrderDetailHeader(
              order: order,
              onBack: () => Navigator.pop(context),
              onEdit: () async {
                bool showWarning = (order.orderStatus == OrderStatus.completed && order.paymentStatus == PaymentStatus.completed) ||
                    (role != 'owner' && role != 'admin' && !(order.orderStatus == OrderStatus.notStarted || order.orderStatus == OrderStatus.failed || order.orderStatus == OrderStatus.resolving));
                
                if (showWarning) {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(AppLocalizations.tr('warning')),
                      content: Text(AppLocalizations.tr('order_completed_edit_warn')),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppLocalizations.tr('cancel'))),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppLocalizations.tr('edit'), style: const TextStyle(color: Colors.orange))),
                      ],
                    ),
                  );
                  if (confirm != true) return;
                }
                if (context.mounted) OrderActionModal.show(context, order);
              },
              onDelete: () async {
                bool showWarning = order.orderStatus != OrderStatus.notStarted || order.paymentStatus != PaymentStatus.notStarted;
                
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(showWarning ? AppLocalizations.tr('delete_order_warning_title') : AppLocalizations.tr('delete')),
                    content: Text(showWarning 
                        ? AppLocalizations.tr('delete_order_warning_content')
                        : AppLocalizations.tr('delete_order_confirm')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(AppLocalizations.tr('cancel')),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(AppLocalizations.tr('delete'), style: const TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await projectController.deleteOrder(order.id);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(
                      builder: (context) {
                        final project = projectController.projects.firstWhere(
                          (p) => p.id == order.projectId,
                          orElse: () => Project(
                            id: '',
                            name: AppLocalizations.tr('project'),
                            budget: 0,
                            startDate: DateTime.now(),
                            endDate: DateTime.now(),
                          ),
                        );
                        return Breadcrumb(
                          items: [
                            BreadcrumbItem(
                              label: AppLocalizations.tr('project'),
                              onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
                            ),
                            BreadcrumbItem(
                              label: project.name,
                              onTap: () => Navigator.pop(context),
                            ),
                            BreadcrumbItem(label: order.name),
                          ],
                        );
                      }
                    ),
                    const SizedBox(height: 8),
                    OrderStatusBanner(order: order),
                    OrderIssueCard(
                      order: order,
                      onResolve: (reason, task, newStatus) {
                        final updatedOrder = order.copyWith(
                          orderStatus: newStatus,
                          failedReason: reason,
                          resolutionTask: task,
                        );
                        _updateStatusDirect(updatedOrder, order.orderStatus);
                      },
                    ),
                    OrderDetailStatusCards(
                      order: order,
                      payments: payments,
                    ),
                    const SizedBox(height: 24),

                    OrderItemsList(items: items, order: order),
                    const SizedBox(height: 24),

                    ExpenseManagementPanel(order: order),
                    const SizedBox(height: 24),

                    OrderCostSummary(order: order),
                    const SizedBox(height: 24),

                    OrderPaymentHistory(
                      payments: payments,
                      order: order,
                      role: role,
                      onPaymentTap: (p) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentDetailScreen(
                              paymentId: p.id,
                              order: order,
                              role: role,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    OrderInvoiceSection(order: order),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),


              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).dividerColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<OrderStatus>(
                            isExpanded: true,
                            dropdownColor: Theme.of(context).cardColor,
                            value: order.orderStatus,
                            icon: Icon(Icons.arrow_drop_down, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                            items: getValidNextOrderStatuses(order.orderStatus).map((status) {
                              return DropdownMenuItem<OrderStatus>(
                                value: status,
                                child: Text(
                                  orderStatusToString(status),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (newStatus) {
                              if (newStatus != null && newStatus != order.orderStatus) {
                                _showStatusConfirmDialog(order, newStatus);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }


}
