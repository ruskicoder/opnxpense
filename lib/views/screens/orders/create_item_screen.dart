import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/currency_formatter.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_config.dart';

class CreateItemScreen extends StatefulWidget {
  final String orderId;
  final String projectId;
  const CreateItemScreen({super.key, required this.orderId, required this.projectId});

  @override
  State<CreateItemScreen> createState() => _CreateItemScreenState();
}

class _CreateItemScreenState extends State<CreateItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();
  final _unitController = TextEditingController(text: 'Cái');
  final _variantController = TextEditingController();
  double _subtotal = 0.0;

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(_updateCalculations);
    _unitPriceController.addListener(_updateCalculations);
  }

  void _updateCalculations() {
    final qty = double.tryParse(_quantityController.text.trim()) ?? 0.0;
    final price = CurrencyInputFormatter.extractDouble(_unitPriceController.text.trim());
    setState(() {
      _subtotal = qty * price;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _unitController.dispose();
    _variantController.dispose();
    super.dispose();
  }

  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      final quantity = double.tryParse(_quantityController.text.trim()) ?? 0.0;
      final unitPrice = CurrencyInputFormatter.extractDouble(_unitPriceController.text.trim());
      final unit = _unitController.text.trim();

      if (unit.isNotEmpty && !appConfig.uomList.contains(unit)) {
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Đơn vị đo mới'),
            content: Text('Đơn vị "$unit" chưa có trong cơ sở dữ liệu. Bạn có muốn lưu lại không?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bỏ qua')),
              TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Lưu lại')),
            ],
          ),
        );
        if (confirm == true) {
          await appConfig.addUom(unit);
          await projectController.saveUomsToDb(appConfig.uomList);
        }
      }

      final newItem = OrderItem(
        id: const Uuid().v4(),
        orderId: widget.orderId,
        name: _nameController.text.trim(),
        category: 'Chung', // Set category silently behind the scenes for analytics consistency
        quantity: quantity,
        unitPrice: unitPrice,
        unit: unit,
        variant: _variantController.text.trim().isEmpty ? null : _variantController.text.trim(),
      );

      await projectController.addItemToOrder(newItem, projectId: widget.projectId);
      if (mounted) Navigator.pop(context);
    }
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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Thêm Vật Tư',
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
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: 'Tên vật tư',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  filled: true,
                  fillColor: Theme.of(context).dividerColor,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                ),
                validator: (val) => val == null || val.isEmpty
                    ? 'Vui lòng nhập tên vật tư'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              double val = double.tryParse(_quantityController.text) ?? 1.0;
                              if (val > 1) {
                                _quantityController.text = (val - 1).toStringAsFixed(val % 1 == 0 ? 0 : 1);
                              }
                            },
                          ),
                          Expanded(
                            child: TextFormField(
                              controller: _quantityController,
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                labelText: 'Số lượng',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 8),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              double val = double.tryParse(_quantityController.text) ?? 0.0;
                              _quantityController.text = (val + 1).toStringAsFixed(val % 1 == 0 ? 0 : 1);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).dividerColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      child: Autocomplete<String>(
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return appConfig.uomList;
                          }
                          return appConfig.uomList.where((String option) {
                            return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (String selection) {
                          _unitController.text = selection;
                        },
                        fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                          if (textEditingController.text.isEmpty && _unitController.text.isNotEmpty) {
                            textEditingController.text = _unitController.text;
                          }
                          textEditingController.addListener(() {
                            _unitController.text = textEditingController.text;
                          });
                          return TextFormField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: const InputDecoration(
                              labelText: 'Đơn vị tính',
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _variantController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: 'Variant / Biến thể (VD: Màu đỏ, size L...)',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  filled: true,
                  fillColor: Theme.of(context).dividerColor,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unitPriceController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: InputDecoration(
                  labelText: 'Đơn giá',
                  labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                  filled: true,
                  fillColor: Theme.of(context).dividerColor,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary)),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Nhập đơn giá';
                  double p = CurrencyInputFormatter.extractDouble(val);
                  if (p <= 0) return 'Giá > 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tổng tạm tính:', style: TextStyle(fontSize: 14)),
                    Text(
                      AppFormat.currency(_subtotal),
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text(
                    'Thêm Vật Tư',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
