import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../widgets/orders/forms/order_status_dropdowns.dart';
import '../../widgets/orders/forms/order_general_info_form.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../utils/ui_helpers.dart';
import '../../../services/currency_service.dart';
import '../../../services/app_localizations.dart';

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
  late String _selectedCurrency;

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
    _selectedCurrency = _order!.currency;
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
        AppUI.showToast(context, AppLocalizations.tr(context, 'cannot_change_cancelled_order_status'), type: ToastType.error);
        return;
      }

      if (_orderStatus == OrderStatus.cancelled &&
          _order!.paymentStatus == PaymentStatus.completed) {
        if (_order!.orderStatus != OrderStatus.failed &&
            _order!.orderStatus != OrderStatus.resolving) {
          AppUI.showToast(context, AppLocalizations.tr(context, 'cannot_cancel_paid_order'), type: ToastType.error);
          return;
        }
      }

      if (_order!.orderStatus == OrderStatus.failed &&
          (_orderStatus == OrderStatus.completed ||
              _orderStatus == OrderStatus.cancelled)) {
        AppUI.showToast(context, AppLocalizations.tr(context, 'must_resolve_failed_order_first'), type: ToastType.warning);
        return;
      }

      if (_order!.orderStatus == OrderStatus.notStarted &&
          _orderStatus == OrderStatus.completed) {
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(AppLocalizations.tr(context, 'warning_title')),
            content: Text(
              AppLocalizations.tr(context, 'skip_to_completed_confirm'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(AppLocalizations.tr(context, 'cancel')),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _checkCurrencyAndSave();
                },
                child: Text(AppLocalizations.tr(context, 'sure_btn')),
              ),
            ],
          ),
        );
        return;
      }
      
      _checkCurrencyAndSave();
    }
  }

  void _checkCurrencyAndSave() {
    if (_selectedCurrency != _order!.currency) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: Theme.of(dialogContext).cardColor,
          title: Text(AppLocalizations.tr(context, 'order_currency_change_title')),
          content: Text(
            AppLocalizations.tr(context, 'order_currency_change_body')
                .replaceAll('{old}', _order!.currency)
                .replaceAll('{new}', _selectedCurrency),
            style: TextStyle(color: Theme.of(dialogContext).colorScheme.onSurface),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppLocalizations.tr(context, 'cancel')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _executeSave(convertValues: false);
              },
              child: Text(AppLocalizations.tr(context, 'currency_option_symbol_only')),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _executeSave(convertValues: true);
              },
              child: Text(AppLocalizations.tr(context, 'currency_option_convert_rate')),
            ),
          ],
        ),
      );
    } else {
      _executeSave(convertValues: false);
    }
  }

  void _executeSave({bool convertValues = false}) async {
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

    if (_selectedCurrency != _order!.currency) {
      await projectController.updateOrderCurrency(
        updatedOrder,
        _selectedCurrency,
        convertValues: convertValues,
      );
    } else {
      await projectController.updateOrder(updatedOrder);
    }

    if (mounted) Navigator.pop(context);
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
                  AppLocalizations.tr(context, 'edit_order_title'),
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
                      title: AppLocalizations.tr(context, 'general_info'),
                      icon: Icons.info_outline,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          OrderGeneralInfoForm(
                            nameController: _nameController,
                            supplierController: _supplierController,
                            goodsTypeController: _goodsTypeController,
                            noteController: _noteController,
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCurrency,
                            dropdownColor: Theme.of(context).cardColor,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: InputDecoration(
                              labelText: AppLocalizations.tr(context, 'order_currency_label'),
                              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5), fontSize: 14),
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
                            items: CurrencyService.currencySymbols.keys.map((code) {
                              final symbol = CurrencyService.currencySymbols[code]!;
                              return DropdownMenuItem<String>(
                                value: code,
                                child: Text('$code ($symbol)'),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedCurrency = val;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    BentoCard(
                      title: AppLocalizations.tr(context, 'order_status_section'),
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
                child: Text(AppLocalizations.tr(context, 'save_changes_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

