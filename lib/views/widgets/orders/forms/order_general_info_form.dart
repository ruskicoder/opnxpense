import 'package:flutter/material.dart';
import '../../../../services/app_localizations.dart';

class OrderGeneralInfoForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController supplierController;
  final TextEditingController goodsTypeController;
  final TextEditingController noteController;

  const OrderGeneralInfoForm({
    super.key,
    required this.nameController,
    required this.supplierController,
    required this.goodsTypeController,
    required this.noteController,
  });

  InputDecoration _inputDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5), fontSize: 14),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: nameController,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          decoration: _inputDecoration(context, AppLocalizations.tr(context, 'order_code_name_label')).copyWith(
            hintText: AppLocalizations.tr(context, 'order_code_hint'),
            hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5)),
          ),
          validator: (val) => val == null || val.isEmpty ? AppLocalizations.tr(context, 'required_err') : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: supplierController,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          decoration: _inputDecoration(context, AppLocalizations.tr(context, 'platform_place_label')).copyWith(
            hintText: AppLocalizations.tr(context, 'platform_place_hint'),
            hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5)),
          ),
          validator: (val) => val == null || val.isEmpty ? AppLocalizations.tr(context, 'required_err') : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: goodsTypeController,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          decoration: _inputDecoration(context, AppLocalizations.tr(context, 'goods_type_label')).copyWith(
            hintText: AppLocalizations.tr(context, 'goods_type_hint'),
            hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5)),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: noteController,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
          decoration: _inputDecoration(context, AppLocalizations.tr(context, 'notes_optional_label')),
          maxLines: 2,
        ),
      ],
    );
  }
}
