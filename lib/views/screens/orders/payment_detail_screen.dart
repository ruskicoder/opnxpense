import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/app_format.dart';
import '../../../utils/status_helpers.dart';
import '../../../utils/currency_formatter.dart';
import '../../../utils/ui_helpers.dart';
import '../../widgets/banners/snackbar_banner.dart';

class PaymentDetailScreen extends StatefulWidget {
  final String paymentId;
  final Order order;
  final String role;

  const PaymentDetailScreen({
    super.key,
    required this.paymentId,
    required this.order,
    required this.role,
  });

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  
  bool _isEditing = false;
  Payment? _payment;

  // Controllers for edit mode
  late TextEditingController _amountController;
  late TextEditingController _transactionIdController;
  late TextEditingController _noteController;
  late TextEditingController _purchaserController;
  late TextEditingController _accountNumberController;

  late PaymentMethod _method;
  late PaymentStatus _status;
  late DateTime _transactionDate;

  @override
  void initState() {
    super.initState();
    _loadPayment();
    projectController.addListener(_onProjectDataChanged);
  }

  @override
  void dispose() {
    projectController.removeListener(_onProjectDataChanged);
    if (_isEditing) {
      _amountController.dispose();
      _transactionIdController.dispose();
      _noteController.dispose();
      _purchaserController.dispose();
      _accountNumberController.dispose();
    }
    super.dispose();
  }

  void _onProjectDataChanged() {
    _loadPayment();
  }

  void _loadPayment() {
    final payments = projectController.getPaymentsForOrder(widget.order.id);
    final idx = payments.indexWhere((p) => p.id == widget.paymentId);
    if (idx != -1) {
      setState(() {
        _payment = payments[idx];
      });
    } else {
      setState(() {
        _payment = null;
      });
    }
  }

  void _initEditForm() {
    if (_payment == null) return;
    
    final formatter = NumberFormat('#,###', 'vi_VN');
    
    _amountController = TextEditingController(text: formatter.format(_payment!.amount));
    _transactionIdController = TextEditingController(text: _payment!.transactionId);
    _noteController = TextEditingController(text: _payment!.note ?? '');
    _purchaserController = TextEditingController(text: _payment!.purchaser ?? '');
    _accountNumberController = TextEditingController(text: _payment!.accountNumber ?? '');

    _method = _payment!.method;
    _status = _payment!.status;
    _transactionDate = _payment!.transactionDate;
  }

  void _toggleEdit() {
    if (!_isEditing) {
      _initEditForm();
    }
    setState(() {
      _isEditing = !_isEditing;
    });
  }

  Future<void> _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      double amount = CurrencyInputFormatter.extractDouble(_amountController.text.trim());
      if (amount <= 0) {
        AppUI.showToast(context, 'Số tiền phải lớn hơn 0', type: ToastType.error);
        return;
      }

      final updatedPayment = _payment!.copyWith(
        amount: amount,
        transactionId: _transactionIdController.text.trim(),
        note: _noteController.text.trim(),
        purchaser: _purchaserController.text.trim(),
        accountNumber: _accountNumberController.text.trim(),
        method: _method,
        status: _status,
        transactionDate: _transactionDate,
      );

      final oldStatus = _payment!.status;

      if (_status != oldStatus) {
        bool showWarning = _status == PaymentStatus.completed || _status == PaymentStatus.cancelled || _status == PaymentStatus.failed;
        if (showWarning) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Cảnh báo thay đổi trạng thái'),
              content: Text('Bạn có chắc chắn muốn đổi trạng thái thành "${paymentStatusToString(_status)}"?\n\nHành động này có thể khóa giao dịch và không thể hoàn tác nếu hoàn tất.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Hủy')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Đồng ý')),
              ],
            ),
          );
          if (confirm != true) return;
        }
      }

      await projectController.updatePayment(updatedPayment, oldStatus: oldStatus);
      if (mounted) {
        TopBanner.show(context, 'Đã cập nhật giao dịch');
        setState(() {
          _isEditing = false;
        });
      }
    }
  }

  void _deletePayment() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa thanh toán?'),
        content: const Text('Bạn có chắc chắn muốn xóa khoản thanh toán này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Xóa', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await projectController.deletePayment(_payment!.id);
      if (mounted) {
        Navigator.pop(context);
        TopBanner.show(context, 'Đã xóa thanh toán');
      }
    }
  }

  Widget _buildReadOnlyField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.isNotEmpty ? value : '—',
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 14),
      filled: true,
      fillColor: Theme.of(context).dividerColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_payment == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết giao dịch')),
        body: const Center(child: Text('Giao dịch không tồn tại hoặc đã bị xóa.')),
      );
    }

    final p = _payment!;
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');
    bool canEdit = p.status != PaymentStatus.completed || widget.role == 'owner';
    bool canDelete = p.status != PaymentStatus.completed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết giao dịch'),
        actions: [
          if (canEdit && !_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: _toggleEdit,
            ),
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _toggleEdit,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _isEditing ? _buildEditMode() : _buildReadMode(p, dateFormatter),
        ),
      ),
      bottomNavigationBar: _isEditing ? _buildEditBottomBar() : _buildReadBottomBar(canDelete),
    );
  }

  Widget _buildReadMode(Payment p, DateFormat dateFormatter) {
    Color statusColor = Theme.of(context).colorScheme.primary;
    if (p.status == PaymentStatus.failed) statusColor = Theme.of(context).colorScheme.error;
    if (p.status == PaymentStatus.inProgress) statusColor = const Color(0xFFFFC107);
    if (p.status == PaymentStatus.notStarted) statusColor = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Text(
                AppFormat.currency(p.amount),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withValues(alpha: 0.2)),
                ),
                child: Text(
                  paymentStatusToString(p.status),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        const Divider(),
        const SizedBox(height: 16),
        _buildReadOnlyField('Mã giao dịch (ID)', p.id),
        _buildReadOnlyField('Ngày thực hiện', dateFormatter.format(p.transactionDate)),
        _buildReadOnlyField('Phương thức', paymentMethodToString(p.method)),
        if (p.transactionId.isNotEmpty) _buildReadOnlyField('Mã đối soát / Tham chiếu', p.transactionId),
        if (p.purchaser != null && p.purchaser!.isNotEmpty) _buildReadOnlyField('Người mua / Người nộp', p.purchaser!),
        if (p.accountNumber != null && p.accountNumber!.isNotEmpty) _buildReadOnlyField('Số tài khoản / Thẻ', p.accountNumber!),
        _buildReadOnlyField('Ghi chú', p.note ?? ''),
      ],
    );
  }

  Widget _buildEditMode() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _amountController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            keyboardType: TextInputType.number,
            inputFormatters: [CurrencyInputFormatter()],
            decoration: _inputDecoration('Số tiền'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Vui lòng nhập số tiền';
              double? amount = CurrencyInputFormatter.extractDouble(value);
              if (amount <= 0) return 'Số tiền không hợp lệ';
              return null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<PaymentStatus>(
            value: _status,
            decoration: _inputDecoration('Trạng thái'),
            items: PaymentStatus.values.map((status) {
              return DropdownMenuItem(
                value: status,
                child: Text(paymentStatusToString(status)),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _status = val);
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<PaymentMethod>(
            value: _method,
            decoration: _inputDecoration('Phương thức thanh toán'),
            items: PaymentMethod.values.map((method) {
              return DropdownMenuItem(
                value: method,
                child: Text(paymentMethodToString(method)),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _method = val);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _transactionIdController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: _inputDecoration('Mã đối soát / Tham chiếu'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _purchaserController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: _inputDecoration('Người mua / Người nộp'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _accountNumberController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: _inputDecoration('Số tài khoản / Số thẻ'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _noteController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            maxLines: 3,
            decoration: _inputDecoration('Ghi chú'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildReadBottomBar(bool canDelete) {
    if (!canDelete) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextButton.icon(
        onPressed: _deletePayment,
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.delete_outline),
        label: const Text('Xóa giao dịch này', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildEditBottomBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _saveChanges,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Lưu thay đổi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}
