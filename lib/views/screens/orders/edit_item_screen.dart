import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../utils/currency_formatter.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_config.dart';
import '../../../services/app_localizations.dart';

class EditItemScreen extends StatefulWidget {
  final OrderItem item;
  final String projectId;
  
  const EditItemScreen({super.key, required this.item, required this.projectId});

  @override
  State<EditItemScreen> createState() => _EditItemScreenState();
}

class _EditItemScreenState extends State<EditItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _variantController;
  late final TextEditingController _quantityController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _unitController;
  double _subtotal = 0.0;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _variantController = TextEditingController(text: widget.item.variant ?? '');
    _quantityController = TextEditingController(
      text: widget.item.quantity.toStringAsFixed(widget.item.quantity % 1 == 0 ? 0 : 1)
    );
    _unitPriceController = TextEditingController(
      text: CurrencyInputFormatter.formatDouble(widget.item.unitPrice)
    );
    _unitController = TextEditingController(text: widget.item.unit);
    
    _subtotal = widget.item.quantity * widget.item.unitPrice;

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
    _variantController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
      filled: true,
      fillColor: Theme.of(context).dividerColor,
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
    );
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
            title: Text(AppLocalizations.tr(context, 'new_uom_title')),
            content: Text(AppLocalizations.tr(context, 'new_uom_confirm').replaceAll('{unit}', unit)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppLocalizations.tr(context, 'skip'))),
              TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppLocalizations.tr(context, 'save_uom_btn'))),
            ],
          ),
        );
        if (confirm == true) {
          await appConfig.addUom(unit);
          await projectController.saveUomsToDb(appConfig.uomList);
        }
      }

      final updatedItem = widget.item.copyWith(
        name: _nameController.text.trim(),
        category: 'Chung',
        variant: _variantController.text.trim().isEmpty ? null : _variantController.text.trim(),
        quantity: quantity,
        unitPrice: unitPrice,
        unit: unit,
      );

      await projectController.updateItem(updatedItem);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppLocalizations.tr(context, 'edit_item_title')),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: _inputDecoration(AppLocalizations.tr(context, 'item_name_label')),
                validator: (val) =>
                    val == null || val.isEmpty ? AppLocalizations.tr(context, 'item_name_required') : null,
              ),
              const SizedBox(height: 16),
              // Variant field
              TextFormField(
                controller: _variantController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: _inputDecoration(AppLocalizations.tr(context, 'variant_label')),
              ),
              const SizedBox(height: 16),
              // Quantity stepper + Unit autocomplete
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
                              decoration: InputDecoration(
                                labelText: AppLocalizations.tr(context, 'quantity_label'),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 8),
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
                            decoration: InputDecoration(
                              labelText: AppLocalizations.tr(context, 'uom_label'),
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
              // Unit price
              TextFormField(
                controller: _unitPriceController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                decoration: _inputDecoration(AppLocalizations.tr(context, 'unit_price_label')),
                keyboardType: TextInputType.number,
                inputFormatters: [CurrencyInputFormatter()],
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return AppLocalizations.tr(context, 'unit_price_required');
                  double p = CurrencyInputFormatter.extractDouble(val);
                  if (p <= 0) return AppLocalizations.tr(context, 'price_greater_than_zero');
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // LIVE SUBTOTAL DISPLAY (THIS IS THE MISSING PART)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.tr(context, 'subtotal_label'), style: const TextStyle(fontSize: 14)),
                    Text(
                      AppFormat.currency(_subtotal),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                  padding: const EdgeInsets.all(16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(AppLocalizations.tr(context, 'save_changes_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
