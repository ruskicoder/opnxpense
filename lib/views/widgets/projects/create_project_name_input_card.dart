import 'package:flutter/material.dart';
import '../../widgets/cards/bento_card.dart';
import '../../../../services/app_localizations.dart';

class CreateProjectNameInputCard extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController descController;
  final String type;
  final ValueChanged<String?> onTypeChanged;

  const CreateProjectNameInputCard({
    super.key,
    required this.nameController,
    required this.descController,
    required this.type,
    required this.onTypeChanged,
  });

  IconData _getIconForType(String type) {
    switch (type) {
      case 'Xây dựng':
        return Icons.construction;
      case 'Sự kiện':
        return Icons.event;
      case 'Phần mềm':
        return Icons.computer;
      case 'Sản xuất':
        return Icons.precision_manufacturing;
      case 'Đi chợ':
        return Icons.shopping_cart_outlined;
      case 'Mua sắm':
        return Icons.checkroom_outlined;
      case 'Khác':
      default:
        return Icons.memory;
    }
  }

  String _getTypeLabel(BuildContext context, String type) {
    switch (type) {
      case 'Xây dựng':
        return AppLocalizations.tr(context, 'project_type_construction');
      case 'Sự kiện':
        return AppLocalizations.tr(context, 'project_type_event');
      case 'Phần mềm':
        return AppLocalizations.tr(context, 'project_type_software');
      case 'Sản xuất':
        return AppLocalizations.tr(context, 'project_type_manufacturing');
      case 'Đi chợ':
        return AppLocalizations.tr(context, 'project_type_market');
      case 'Mua sắm':
        return AppLocalizations.tr(context, 'project_type_shopping');
      case 'Khác':
      default:
        return AppLocalizations.tr(context, 'project_type_other');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      title: AppLocalizations.tr(context, 'general_info_section'),
      icon: Icons.info_outline,
      child: Column(
        children: [
          TextFormField(
            controller: nameController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: AppLocalizations.tr(context, 'project_name_label'),
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            validator: (val) => val == null || val.isEmpty
                ? AppLocalizations.tr(context, 'project_name_required_err')
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: descController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: AppLocalizations.tr(context, 'desc_label'),
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: type,
            dropdownColor: Theme.of(context).cardColor,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              labelText: AppLocalizations.tr(context, 'project_type_label'),
              labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
              filled: true,
              fillColor: Theme.of(context).scaffoldBackgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).dividerColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            items:
                [
                      'Xây dựng',
                      'Sự kiện',
                      'Phần mềm',
                      'Sản xuất',
                      'Đi chợ',
                      'Mua sắm',
                      'Khác',
                    ]
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Row(
                          children: [
                            Icon(
                              _getIconForType(t),
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(_getTypeLabel(context, t)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
            onChanged: onTypeChanged,
          ),
        ],
      ),
    );
  }
}
