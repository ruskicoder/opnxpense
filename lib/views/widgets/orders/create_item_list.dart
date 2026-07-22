import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../utils/currency_formatter.dart';
import '../../../../utils/app_format.dart';
import '../../../../services/app_config.dart';
import '../../../../services/app_localizations.dart';


class TempItem {
  final TextEditingController nameController;
  final TextEditingController qtyController;
  final TextEditingController priceController;
  final TextEditingController unitController;
  final TextEditingController variantController;

  TempItem()
    : nameController = TextEditingController(),
      qtyController = TextEditingController(text: '1'),
      priceController = TextEditingController(text: ''),
      unitController = TextEditingController(text: ''),
      variantController = TextEditingController();

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
    priceController.dispose();
    unitController.dispose();
    variantController.dispose();
  }

  double get total =>
      (double.tryParse(qtyController.text) ?? 0.0) *
      CurrencyInputFormatter.extractDouble(priceController.text);
}

class CreateItemList extends StatelessWidget {
  final List<TempItem> items;
  final VoidCallback onAdd;
  final void Function(int) onRemove;

  const CreateItemList({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  InputDecoration _inputDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.7), fontSize: 13),
      filled: true,
      fillColor: Theme.of(context).dividerColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...items.asMap().entries.map((entry) {
          int index = entry.key;
          TempItem item = entry.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    if (items.length > 1)
                      GestureDetector(
                        onTap: () => onRemove(index),
                        child: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.error,
                          size: 22,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: item.nameController,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: _inputDecoration(context, 'Tên sản phẩm'),
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Bắt buộc' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: item.variantController,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: _inputDecoration(context, 'Biến thể / Variant (VD: Màu đỏ, size L...)'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: item.qtyController,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        decoration: _inputDecoration(context, 'SL').copyWith(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 12),
                          prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          suffixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          prefixIcon: InkWell(
                            onTap: () {
                              double current = double.tryParse(item.qtyController.text) ?? 1;
                              if (current > 1) {
                                item.qtyController.text = (current - 1).toString().replaceAll(RegExp(r'\.0$'), '');
                              }
                            },
                            child: Icon(Icons.remove, size: 18, color: Theme.of(context).colorScheme.onSurface),
                          ),
                          suffixIcon: InkWell(
                            onTap: () {
                              double current = double.tryParse(item.qtyController.text) ?? 0;
                              item.qtyController.text = (current + 1).toString().replaceAll(RegExp(r'\.0$'), '');
                            },
                            child: Icon(Icons.add, size: 18, color: Theme.of(context).colorScheme.onSurface),
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Nhập SL';
                          double? q = double.tryParse(val.trim());
                          if (q == null) return 'Phải là số';
                          if (q <= 0) return 'SL > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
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
                          item.unitController.text = selection;
                        },
                        fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
                          // Sync initial value if any
                          if (item.unitController.text.isNotEmpty && textEditingController.text.isEmpty) {
                            textEditingController.text = item.unitController.text;
                          }
                          // Listen to changes to keep our item.unitController in sync
                          textEditingController.addListener(() {
                            item.unitController.text = textEditingController.text;
                          });
                          
                          return TextFormField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            decoration: _inputDecoration(context, 'ĐVT').copyWith(
                              hintText: AppLocalizations.tr('default_uom_pcs'),
                              hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
                            ),
                          );
                        },
                        optionsViewBuilder: (context, onSelected, options) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4.0,
                              borderRadius: BorderRadius.circular(12),
                              color: Theme.of(context).cardColor,
                              child: SizedBox(
                                width: 100, // Approximate width for the unit dropdown
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  itemBuilder: (BuildContext context, int index) {
                                    final String option = options.elementAt(index);
                                    return InkWell(
                                      onTap: () {
                                        onSelected(option);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(12.0),
                                        child: Text(option, style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: TextFormField(
                        controller: item.priceController,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                        decoration: _inputDecoration(context, 'Đơn giá'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [CurrencyInputFormatter()],
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Nhập đơn giá';
                          double p = CurrencyInputFormatter.extractDouble(val);
                          if (p <= 0) return 'Giá > 0';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                if (item.total > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.tr('subtotal_label'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          AppFormat.currency(item.total),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 8),
        InkWell(
          onTap: onAdd,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                style: BorderStyle.solid, // Flutter doesn't have native dashed border without packages, so use solid thin line
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_circle_outline, color: Theme.of(context).colorScheme.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  AppLocalizations.tr('add_item_title'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
