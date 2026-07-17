import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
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
        title: const Text('Cảnh báo'),
        content: const Text('Đơn hàng chưa thanh toán đủ. Bạn có chắc chắn muốn đánh dấu hoàn tất?'),
        actions: [
           TextButton(onPressed: () => Navigator.pop(c), child: const Text('Hủy')),
           TextButton(onPressed: () { Navigator.pop(c); _updateStatus(order, newStatus); }, child: const Text('Đồng ý')),
        ]
      ));
    } else if (newStatus == OrderStatus.cancelled && order.paymentStatus != PaymentStatus.notStarted && order.paymentStatus != PaymentStatus.cancelled) {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: const Text('Hủy đơn hàng'),
        content: const Text('Đơn hàng này đã có thanh toán. Bạn có muốn tạo giao dịch hoàn tiền (Refund) không?'),
        actions: [
           TextButton(onPressed: () { Navigator.pop(c); _updateStatus(order, newStatus); }, child: const Text('Không')),
           TextButton(onPressed: () { 
             Navigator.pop(c); 
             _updateStatus(order, newStatus); 
             Navigator.push(context, MaterialPageRoute(builder: (_) => CreatePaymentScreen(orderId: order.id)));
           }, child: const Text('Có, tạo Refund')),
        ]
      ));
    } else {
      showDialog(context: context, builder: (c) => AlertDialog(
        title: const Text('Xác nhận'),
        content: Text('Bạn có chắc chắn muốn chuyển trạng thái thành ${orderStatusToString(newStatus)}?'),
        actions: [
           TextButton(onPressed: () => Navigator.pop(c), child: const Text('Hủy')),
           TextButton(onPressed: () { Navigator.pop(c); _updateStatus(order, newStatus); }, child: const Text('Đồng ý')),
        ]
      ));
    }
  }

  void _updateStatusDirect(Order updatedOrder, OrderStatus oldStatus) async {
    await projectController.updateOrder(updatedOrder, oldStatus: oldStatus);
    if (mounted) {
      TopBanner.show(
        context,
        'Đã cập nhật trạng thái đơn hàng',
        actionLabel: 'Hoàn tác',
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
        'Đã cập nhật trạng thái đơn hàng',
        actionLabel: 'Hoàn tác',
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
          title: const Text('Lỗi'),
        ),
        body: const Center(
          child: Text(
            'Không tìm thấy đơn hàng',
            style: TextStyle(color: Colors.black87),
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
                      title: const Text('Cảnh báo'),
                      content: const Text('Đơn hàng này đã hoàn tất hoặc bạn không có đủ quyền hạn. Bạn có chắc chắn muốn sửa không?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                        TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sửa', style: TextStyle(color: Colors.orange))),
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
                    title: Text(showWarning ? 'Cảnh báo: Xóa đơn hàng đang xử lý?' : 'Xóa đơn hàng?'),
                    content: Text(showWarning 
                        ? 'Đơn hàng này đang hoặc đã được xử lý (có giao dịch hoặc đã bắt đầu). Việc xóa có thể gây sai lệch dữ liệu. Bạn có chắc chắn?'
                        : 'Bạn có chắc chắn muốn xóa đơn hàng này?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Xóa', style: TextStyle(color: Colors.red)),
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
                            name: 'Dự án',
                            budget: 0,
                            startDate: DateTime.now(),
                            endDate: DateTime.now(),
                          ),
                        );
                        return Breadcrumb(
                          items: [
                            BreadcrumbItem(
                              label: 'Dự án',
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
