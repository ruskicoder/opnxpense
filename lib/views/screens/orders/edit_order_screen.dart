import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../widgets/orders/forms/order_status_dropdowns.dart';
import '../../widgets/orders/forms/order_general_info_form.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../utils/ui_helpers.dart';

class EditOrderScreen extends StatefulWidget {
  final String orderId;
  const EditOrderScreen({super.key, required this.orderId});

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _supplierController;
  late TextEditingController _goodsTypeController;
  late TextEditingController _noteController;
  late TextEditingController _failedReasonController;
  late TextEditingController _resolutionTaskController;
  bool _isScam = false;

  late OrderStatus _orderStatus;
  Order? _order;

  @override
  void initState() {
    super.initState();
    _order = projectController.orders.firstWhere((o) => o.id == widget.orderId);

    _nameController = TextEditingController(text: _order!.name);
    _supplierController = TextEditingController(text: _order!.supplier);
    _goodsTypeController = TextEditingController(text: _order!.goodsType);
    _noteController = TextEditingController(text: _order!.note ?? '');
    

    _failedReasonController = TextEditingController(
      text: _order!.failedReason ?? '',
    );
    _resolutionTaskController = TextEditingController(
      text: _order!.resolutionTask ?? '',
    );
    _isScam = _order!.isScam;
    _orderStatus = _order!.orderStatus;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _supplierController.dispose();
    _goodsTypeController.dispose();
    _noteController.dispose();
    _failedReasonController.dispose();
    _resolutionTaskController.dispose();
    super.dispose();
  }

  void _saveOrder() {
    if (_formKey.currentState!.validate() && _order != null) {

      if (_order!.orderStatus == OrderStatus.cancelled &&
          _orderStatus != OrderStatus.cancelled) {
        AppUI.showToast(context, 'Không thể thay đổi trạng thái của đơn hàng đã hủy', type: ToastType.error);
        return;
      }

      if (_orderStatus == OrderStatus.cancelled &&
          _order!.paymentStatus == PaymentStatus.completed) {
        if (_order!.orderStatus != OrderStatus.failed &&
            _order!.orderStatus != OrderStatus.resolving) {
          AppUI.showToast(context, 'Không thể hủy đơn hàng đã thanh toán. Vui lòng xử lý hoàn tiền trước', type: ToastType.error);
          return;
        }
      }

      if (_order!.orderStatus == OrderStatus.failed &&
          (_orderStatus == OrderStatus.completed ||
              _orderStatus == OrderStatus.cancelled)) {
        AppUI.showToast(context, 'Phải chuyển sang trạng thái Đang xử lý sự cố (Resolving) trước khi Hoàn tất hoặc Hủy', type: ToastType.warning);
        return;
      }

      if (_order!.orderStatus == OrderStatus.notStarted &&
          _orderStatus == OrderStatus.completed) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cảnh báo'),
            content: const Text(
              'Bạn đang chuyển thẳng đơn hàng từ Chưa bắt đầu sang Hoàn tất. Bạn có chắc chắn?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Hủy'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _executeSave();
                },
                child: const Text('Chắc chắn'),
              ),
            ],
          ),
        );
        return;
      }
      
      _executeSave();
    }
  }

  void _executeSave() {
    final updatedOrder = _order!.copyWith(
      name: _nameController.text.trim(),
      supplier: _supplierController.text.trim(),
      goodsType: _goodsTypeController.text.trim(),
      note: _noteController.text.trim(),
      orderStatus: _orderStatus,
      failedReason:
          (_orderStatus == OrderStatus.failed ||
              _orderStatus == OrderStatus.resolving ||
              _order!.orderStatus == OrderStatus.failed ||
              _order!.orderStatus == OrderStatus.resolving)
          ? _failedReasonController.text.trim()
          : null,
      resolutionTask:
          (_orderStatus == OrderStatus.failed ||
              _orderStatus == OrderStatus.resolving ||
              _order!.orderStatus == OrderStatus.failed ||
              _order!.orderStatus == OrderStatus.resolving)
          ? _resolutionTaskController.text.trim()
          : null,
      isScam: _isScam,
    );

    projectController.updateOrder(updatedOrder);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_order == null) return const SizedBox();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Sửa Đơn Hàng',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Flexible(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                child: Column(
                  children: [
                    BentoCard(
                      title: 'Thông tin chung',
                      icon: Icons.info_outline,
                      child: OrderGeneralInfoForm(
                        nameController: _nameController,
                        supplierController: _supplierController,
                        goodsTypeController: _goodsTypeController,
                        noteController: _noteController,
                      ),
                    ),

                    BentoCard(
                      title: 'Trạng thái đơn hàng',
                      icon: Icons.track_changes_outlined,
                      child: OrderStatusDropdowns(
                        order: _order!,
                        currentStatus: _orderStatus,
                        onStatusChanged: (status) => setState(() => _orderStatus = status),
                        failedReasonController: _failedReasonController,
                        resolutionTaskController: _resolutionTaskController,
                        isScam: _isScam,
                        onScamChanged: (scam) => setState(() => _isScam = scam),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _saveOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Lưu thay đổi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

