import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../utils/currency_formatter.dart';
import '../../../../utils/app_format.dart';
import '../../../../services/app_localizations.dart';

class OrderFinancialForm extends StatelessWidget {
  final TextEditingController vatPercentController;
  final TextEditingController shippingController;
  final TextEditingController discountController;
  final double goodsTotal;
  final String currency;

  const OrderFinancialForm({
    super.key,
    required this.vatPercentController,
    required this.shippingController,
    required this.discountController,
    required this.currency,
    this.goodsTotal = 0.0,
  });

  InputDecoration _inputDecoration(BuildContext context, String label, {String? suffixText}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5), fontSize: 14),
      suffixText: suffixText,
      suffixStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5), fontWeight: FontWeight.bold),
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
    double vatPercent = double.tryParse(vatPercentController.text) ?? 0.0;
    double vatAmount = goodsTotal * vatPercent / 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: vatPercentController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: _inputDecoration(context, 'VAT (%)'),
                validator: (val) {
                  if (val != null && val.trim().isNotEmpty) {
                    final parsed = double.tryParse(val.trim());
                    if (parsed == null) {
                      return AppLocalizations.tr(context, 'invalid_err');
                    }
                    if (parsed > 100) {
                      return 'VAT ≤ 100%';
                    }
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF11998E).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.tr(context, 'vat_amount_label'), style: const TextStyle(color: Color(0xFF11998E), fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      AppFormat.formatWithCodeAndSymbol(vatAmount, currency, AppFormat.getSymbol(currency)),
                      style: const TextStyle(color: Color(0xFF11998E), fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: shippingController,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          decoration: _inputDecoration(
            context,
            AppLocalizations.tr(context, 'shipping_fee_label'),
            suffixText: AppFormat.getSymbol(currency),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: discountController,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          keyboardType: TextInputType.number,
          inputFormatters: [CurrencyInputFormatter()],
          decoration: _inputDecoration(
            context,
            AppLocalizations.tr(context, 'discount_label'),
            suffixText: AppFormat.getSymbol(currency),
          ),
        ),
      ],
    );
  }
}
