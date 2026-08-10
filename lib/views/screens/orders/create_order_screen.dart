import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/currency_formatter.dart';
import '../../widgets/orders/create_item_list.dart';
import '../../widgets/orders/forms/order_general_info_form.dart';
import '../../widgets/orders/forms/order_date_picker.dart';
import '../../widgets/orders/forms/order_financial_form.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../utils/ui_helpers.dart';
import '../../../utils/app_format.dart';
import '../../../services/currency_service.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';

class CreateOrderScreen extends StatefulWidget {
  final String projectId;
  const CreateOrderScreen({super.key, required this.projectId});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _supplierController = TextEditingController();
  final _noteController = TextEditingController();
  final _goodsTypeController = TextEditingController();

  final _vatPercentController = TextEditingController(text: '0');
  final _shippingController = TextEditingController(text: '0');
  final _discountController = TextEditingController(text: '0');

  DateTime _orderDate = DateTime.now();

  final List<TempItem> _items = [];

  double _goodsTotal = 0;
  double _totalAmount = 0;
  String _selectedCurrency = appConfig.currencyCode;

  @override
  void initState() {
    super.initState();

    _vatPercentController.addListener(_calculateTotal);
    _shippingController.addListener(_calculateTotal);
    _discountController.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _supplierController.dispose();
    _noteController.dispose();
    _goodsTypeController.dispose();
    _vatPercentController.dispose();
    _shippingController.dispose();
    _discountController.dispose();
    for (var item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _addItem() {
    setState(() {
      final newItem = TempItem();
      newItem.qtyController.addListener(_calculateTotal);
      newItem.priceController.addListener(_calculateTotal);
      _items.add(newItem);
    });
    _calculateTotal();
  }

  void _removeItem(int index) {
    setState(() {
      final item = _items.removeAt(index);
      item.qtyController.removeListener(_calculateTotal);
      item.priceController.removeListener(_calculateTotal);
      item.dispose();
    });
    _calculateTotal();
  }

  void _calculateTotal() {
    double goods = 0;
    for (var item in _items) {
      goods += item.total;
    }

    double vatPercent = double.tryParse(_vatPercentController.text) ?? 0.0;
    double shipping = double.tryParse(_shippingController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
    double discount = double.tryParse(_discountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;

    double vatAmount = goods * vatPercent / 100;
    double calculatedTotal = goods + vatAmount + shipping - discount;
    if (calculatedTotal < 0) calculatedTotal = 0;

    setState(() {
      _goodsTotal = goods;
      _totalAmount = calculatedTotal;
    });
  }

  void _saveOrder() {
    if (_formKey.currentState!.validate()) {
      if (_items.isEmpty ||
          _items.any((i) => i.nameController.text.trim().isEmpty)) {
        AppUI.showToast(context, AppLocalizations.tr(context, 'enter_all_product_names'), type: ToastType.warning);
        return;
      }

      double goods = 0;
      for (var item in _items) {
        goods += item.total;
      }
      double vatPercent = double.tryParse(_vatPercentController.text) ?? 0.0;
      double shipping = double.tryParse(_shippingController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
      double discount = double.tryParse(_discountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0;
      double vatAmount = goods * vatPercent / 100;

      if (vatPercent < 0 || vatPercent > 100) {
        AppUI.showToast(context, AppLocalizations.tr(context, 'vat_range_error'), type: ToastType.error);
        return;
      }

      if (goods + vatAmount + shipping - discount < 0) {
        AppUI.showToast(context, AppLocalizations.tr(context, 'total_cannot_be_less_than_zero'), type: ToastType.error);
        return;
      }

      final creatorName = AppLocalizations.tr(context, 'admin_role');
      final project = projectController.projects.firstWhere(
        (p) => p.id == widget.projectId,
      );
      final role = 'owner';

      final orders = projectController.getOrdersForProject(project.id);
      final spent = orders
          .where((o) => projectController.isOrderValidSpent(o))
          .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
      final processing = orders
          .where((o) => projectController.isOrderProcessing(o))
          .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
      final disputed = orders
          .where((o) => projectController.isOrderDisputed(o))
          .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
      final remaining = project.budget - (spent + processing + disputed);

      final orderRate = appConfig.getRate(_selectedCurrency);
      final defaultRate = appConfig.getRate(appConfig.currencyCode);
      final totalAmountInDefault = _totalAmount * (defaultRate / orderRate);

      if (totalAmountInDefault > remaining) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(
              AppLocalizations.tr(context, 'out_of_budget_title'),
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              AppLocalizations.tr(context, 'out_of_budget_confirm')
                  .replaceAll('{orderAmount}', AppFormat.formatDual(_totalAmount, _selectedCurrency, orderRate))
                  .replaceAll('{remainingBudget}', AppFormat.currency(remaining)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppLocalizations.tr(context, 'cancel'),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _executeSaveOrder(creatorName, role);
                },
                child: Text(
                  AppLocalizations.tr(context, 'agree'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      } else {
        _executeSaveOrder(creatorName, role);
      }
    }
  }

  void _executeSaveOrder(String creatorName, String role) {
    final orderId = const Uuid().v4();

    final newOrder = Order(
      id: orderId,
      projectId: widget.projectId,
      name: _nameController.text.trim(),
      supplier: _supplierController.text.trim(),
      orderDate: _orderDate,
      orderStatus: OrderStatus.notStarted,
      paymentStatus: PaymentStatus.notStarted,
      goodsTotal: _goodsTotal.toDouble(),
      calculatedTotal: _totalAmount,
      currency: _selectedCurrency,
      exchangeRate: appConfig.getRate(_selectedCurrency),
      expenses: [
        OrderExpense(name: 'VAT', value: double.tryParse(_vatPercentController.text) ?? 0.0, isPercentage: true, operant: '+'),
        OrderExpense(name: 'Shipping', value: double.tryParse(_shippingController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0, isPercentage: false, operant: '+'),
        OrderExpense(name: 'Discount', value: double.tryParse(_discountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0.0, isPercentage: false, operant: '-'),
      ],
      note: _noteController.text.trim(),
      creatorName: creatorName,
      goodsType: _goodsTypeController.text.trim(),
      expectedPaymentMethod: PaymentMethod.bankTransfer,
    );

    projectController.addOrder(newOrder);

    for (var tempItem in _items) {
      final item = OrderItem(
        id: const Uuid().v4(),
        orderId: orderId,
        name: tempItem.nameController.text.trim(),
        category: 'Chung',
        unit: tempItem.unitController.text.trim(),
        quantity: (double.tryParse(tempItem.qtyController.text) ?? 1.0).toDouble(),
        unitPrice: CurrencyInputFormatter.extractDouble(tempItem.priceController.text),
        variant: tempItem.variantController.text.trim().isEmpty
            ? null
            : tempItem.variantController.text.trim(),
      );
      projectController.addItemToOrder(item, projectId: widget.projectId);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                  AppLocalizations.tr(context, 'create_new_order_title'),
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
                      title: AppLocalizations.tr(context, 'general_info_section'),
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
                                _calculateTotal();
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    BentoCard(
                      title: AppLocalizations.tr(context, 'order_date_section'),
                      icon: Icons.calendar_month_outlined,
                      child: OrderDatePicker(
                        orderDate: _orderDate,
                        onDateChanged: (date) {
                          setState(() {
                            _orderDate = date;
                          });
                        },
                      ),
                    ),
                    BentoCard(
                      title: AppLocalizations.tr(context, 'cart_items_section'),
                      icon: Icons.shopping_bag_outlined,
                      child: CreateItemList(
                        items: _items,
                        onRemove: _removeItem,
                        onAdd: _addItem,
                      ),
                    ),
                    BentoCard(
                      title: AppLocalizations.tr(context, 'additional_expenses_section'),
                      icon: Icons.receipt_long_outlined,
                      child: OrderFinancialForm(
                        vatPercentController: _vatPercentController,
                        shippingController: _shippingController,
                        discountController: _discountController,
                        goodsTotal: _goodsTotal,
                        currency: _selectedCurrency,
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.tr(context, 'total_amount_label'),
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 16),
                    ),
                    Text(
                      AppFormat.formatWithCodeAndSymbol(
                        _totalAmount, 
                        _selectedCurrency, 
                        AppFormat.getSymbol(_selectedCurrency)
                      ),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _saveOrder,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(AppLocalizations.tr(context, 'save_order_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
