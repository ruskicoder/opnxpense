import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../utils/currency_formatter.dart';
import 'package:uuid/uuid.dart';
import '../../../main.dart';
import '../../../services/app_config.dart';
import '../../../models/project_models.dart';
import '../../../utils/status_helpers.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../utils/ui_helpers.dart';
import '../../widgets/banners/snackbar_banner.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_localizations.dart';

class CreatePaymentScreen extends StatefulWidget {
  final String orderId;
  const CreatePaymentScreen({super.key, required this.orderId});

  @override
  State<CreatePaymentScreen> createState() => _CreatePaymentScreenState();
}

class _CreatePaymentScreenState extends State<CreatePaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _transactionIdController = TextEditingController();
  final _noteController = TextEditingController();

  PaymentMethod _method = PaymentMethod.bankTransfer;
  PaymentStatus _status = PaymentStatus.notStarted;
  DateTime _transactionDate = DateTime.now();

  List<Order> _unpaidOrders = [];
  Order? _selectedOrder;

  

  @override
  void initState() {
    super.initState();
    final currentOrder = projectController.orders.firstWhere(
      (o) => o.id == widget.orderId,
    );

    _unpaidOrders = projectController
        .getOrdersForProject(currentOrder.projectId)
        .where((o) => o.paymentStatus != PaymentStatus.completed)
        .toList();

    if (_unpaidOrders.isNotEmpty) {
      try {
        _selectedOrder = _unpaidOrders.firstWhere(
          (o) => o.id == widget.orderId,
        );
      } catch (e) {
        _selectedOrder = _unpaidOrders.first;
      }
      _updateRemainingAmount(_selectedOrder);
    }
  }

  void _updateRemainingAmount(Order? order) {
    if (order != null) {
      double totalPaid = projectController.getPaymentsForOrder(order.id)
          .where((p) => p.status == PaymentStatus.completed)
          .fold(0.0, (sum, p) => sum + p.amount);
      double remaining = order.totalAmount - totalPaid;
      if (remaining < 0) remaining = 0;
      final formatter = NumberFormat('#,###', 'vi_VN');
      _amountController.text = remaining > 0 ? formatter.format(remaining) : '0';
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _transactionIdController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _savePayment() {
    if (_formKey.currentState!.validate() && _selectedOrder != null) {
      double amount = CurrencyInputFormatter.extractDouble(_amountController.text.trim());
      if (amount <= 0) {
        AppUI.showToast(context, AppLocalizations.tr(context, 'amount_must_be_greater_than_zero'), type: ToastType.error);
        return;
      }

      double totalPaid = projectController.getPaymentsForOrder(_selectedOrder!.id)
          .where((p) => p.status == PaymentStatus.completed)
          .fold(0.0, (sum, p) => sum + p.amount);
      double remaining = _selectedOrder!.totalAmount - totalPaid;
      
      if (amount > remaining && remaining >= 0) {
        showDialog(context: context, builder: (c) => AlertDialog(
          title: Text(AppLocalizations.tr(context, 'overpayment_title')),
          content: Text(AppLocalizations.tr(context, 'overpayment_confirm').replaceAll('{remaining}', AppFormat.currency(remaining))),
          actions: [
             TextButton(onPressed: () => Navigator.pop(c), child: Text(AppLocalizations.tr(context, 'cancel'))),
             TextButton(onPressed: () { 
               Navigator.pop(c);
               _executeSavePayment(amount);
             }, child: Text(AppLocalizations.tr(context, 'agree'))),
          ]
        ));
      } else {
        _executeSavePayment(amount);
      }
    }
  }

  void _executeSavePayment(double amount) {
    final newPayment = Payment(
      id: const Uuid().v4(),
      orderId: _selectedOrder!.id,
      amount: amount,
      transactionDate: _transactionDate,
      method: _method,
      status: _status,
      transactionId: _transactionIdController.text.trim(),
      note: _noteController.text.trim(),
    );
    projectController.addPayment(newPayment);
    if (context.mounted) {
      Navigator.pop(context);
      TopBanner.show(context, AppLocalizations.tr(context, 'payment_successful_toast'));
    }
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
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                Expanded(
                  child: Text(
                    AppLocalizations.tr(context, 'add_payment_title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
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
                      title: AppLocalizations.tr(context, 'payment_order_section'),
                      icon: Icons.shopping_cart_checkout_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<Order>(
                            initialValue: _selectedOrder,
                            dropdownColor: Theme.of(context).dividerColor,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: _inputDecoration(AppLocalizations.tr(context, 'select_order_label')),
                            items: _unpaidOrders
                                .map(
                                  (o) => DropdownMenuItem<Order>(
                                    value: o,
                                    child: Text(
                                      '${o.name} - ${AppFormat.currency(o.totalAmount)}',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedOrder = val;
                                  _updateRemainingAmount(_selectedOrder);
                                  _status = getValidNextPaymentStatuses(PaymentStatus.notStarted, orderStatus: _selectedOrder?.orderStatus).first;
                                });
                              }
                            },
                            validator: (val) =>
                                val == null ? AppLocalizations.tr(context, 'select_order_required') : null,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppLocalizations.tr(context, 'payment_amount_label'),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.primary, 
                                    fontSize: 15, 
                                    fontWeight: FontWeight.bold
                                  ),
                                ),
                                Expanded(
                                  child: TextFormField(
                                    controller: _amountController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [CurrencyInputFormatter()],
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.5,
                                    ),
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.zero,
                                      suffixText: _selectedOrder != null
                                          ? AppFormat.getSymbol(_selectedOrder!.currency)
                                          : appConfig.currencySymbol,
                                      suffixStyle: TextStyle(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) return AppLocalizations.tr(context, 'payment_amount_required');
                                      double? amount = double.tryParse(val.trim());
                                      if (amount == null || amount <= 0) return AppLocalizations.tr(context, 'invalid_amount_error');
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    BentoCard(
                      title: AppLocalizations.tr(context, 'transaction_info_section'),
                      icon: Icons.receipt_long_outlined,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                               child: DropdownButtonFormField<PaymentMethod>(
                                  isExpanded: true,
                                  initialValue: _method,
                                  dropdownColor: Theme.of(context).dividerColor,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                                  decoration: _inputDecoration(AppLocalizations.tr(context, 'payment_method_label')),
                                  items: PaymentMethod.values
                                      .map(
                                        (m) => DropdownMenuItem(
                                          value: m,
                                          child: Text(
                                            paymentMethodToString(m),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _method = val);
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                               child: DropdownButtonFormField<PaymentStatus>(
                                  isExpanded: true,
                                  initialValue: _status,
                                  dropdownColor: Theme.of(context).dividerColor,
                                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                                  decoration: _inputDecoration(AppLocalizations.tr(context, 'new_status_label')),
                                  items: getValidNextPaymentStatuses(PaymentStatus.notStarted, orderStatus: _selectedOrder?.orderStatus)
                                      .map(
                                        (s) => DropdownMenuItem(
                                          value: s,
                                          child: Text(
                                            paymentStatusToString(s),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _status = val);
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _transactionIdController,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: _inputDecoration(AppLocalizations.tr(context, 'transaction_id_optional_label')),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _noteController,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: _inputDecoration(AppLocalizations.tr(context, 'disbursement_reason_label')),
                            maxLines: 2,
                            validator: (val) => val == null || val.trim().isEmpty
                                ? AppLocalizations.tr(context, 'disbursement_reason_required')
                                : null,
                          ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).dividerColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              title: Text(
                                AppLocalizations.tr(context, 'transaction_date_label'),
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 13),
                              ),
                              subtitle: Text(
                                '${_transactionDate.day}/${_transactionDate.month}/${_transactionDate.year}',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              trailing: Icon(Icons.calendar_month, color: Theme.of(context).colorScheme.primary),
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _transactionDate,
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100),
                                  builder: (context, child) {
                                    return Theme(
                                      data: Theme.of(context).copyWith(
                                        colorScheme: ColorScheme.dark(
                                          primary: Theme.of(context).colorScheme.primary,
                                          onPrimary: Theme.of(context).scaffoldBackgroundColor,
                                          surface: Theme.of(context).cardColor,
                                          onSurface: Theme.of(context).colorScheme.onSurface,
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (date != null) setState(() => _transactionDate = date);
                              },
                            ),
                          ),
                        ],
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
                onPressed: _savePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(AppLocalizations.tr(context, 'pay_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

