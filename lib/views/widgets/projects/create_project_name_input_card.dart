import 'package:flutter/material.dart';
import '../../widgets/cards/bento_card.dart';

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

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      title: 'Thông tin chung',
      icon: Icons.info_outline,
      child: Column(
        children: [
          TextFormField(
            controller: nameController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Tên dự án',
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
                ? 'Vui lòng nhập tên dự án'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: descController,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            decoration: InputDecoration(
              labelText: 'Mô tả',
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
              labelText: 'Loại dự án',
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
                            Text(t),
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
