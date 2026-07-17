import 'package:flutter/material.dart';
import '../../../../../models/project_models.dart';

class ProjectFilterCriteria {
  List<ProjectStatus> statuses;
  String sortBy; // 'newest', 'oldest', 'highest_budget', 'lowest_budget', 'name_asc'

  ProjectFilterCriteria({
    this.statuses = const [],
    this.sortBy = 'newest',
  });
}

class ProjectFilterBottomSheet extends StatefulWidget {
  final ProjectFilterCriteria initialCriteria;

  const ProjectFilterBottomSheet({
    super.key,
    required this.initialCriteria,
  });

  @override
  State<ProjectFilterBottomSheet> createState() => _ProjectFilterBottomSheetState();
}

class _ProjectFilterBottomSheetState extends State<ProjectFilterBottomSheet> {
  late List<ProjectStatus> _selectedStatuses;
  late String _sortBy;

  @override
  void initState() {
    super.initState();
    _selectedStatuses = List.from(widget.initialCriteria.statuses);
    _sortBy = widget.initialCriteria.sortBy;
  }

  void _apply() {
    Navigator.pop(
      context,
      ProjectFilterCriteria(
        statuses: _selectedStatuses,
        sortBy: _sortBy,
      ),
    );
  }

  void _reset() {
    setState(() {
      _selectedStatuses = [];
      _sortBy = 'newest';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 24, left: 24, right: 24, bottom: 32),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bộ lọc & Sắp xếp Dự án',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              TextButton(
                onPressed: _reset,
                child: Text('Đặt lại', style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSectionTitle('Sắp xếp theo'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildChoiceChip('Mới nhất', 'newest', _sortBy, (v) => setState(() => _sortBy = 'newest')),
              _buildChoiceChip('Cũ nhất', 'oldest', _sortBy, (v) => setState(() => _sortBy = 'oldest')),
              _buildChoiceChip('Ngân sách cao nhất', 'highest_budget', _sortBy, (v) => setState(() => _sortBy = 'highest_budget')),
              _buildChoiceChip('Ngân sách thấp nhất', 'lowest_budget', _sortBy, (v) => setState(() => _sortBy = 'lowest_budget')),
              _buildChoiceChip('Tên A-Z', 'name_asc', _sortBy, (v) => setState(() => _sortBy = 'name_asc')),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Trạng thái dự án'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ProjectStatus.values.map((status) {
              final isSelected = _selectedStatuses.contains(status);
              return FilterChip(
                label: Text(_getStatusName(status)),
                selected: isSelected,
                selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                checkmarkColor: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).dividerColor,
                labelStyle: TextStyle(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor),
                ),
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedStatuses.add(status);
                    } else {
                      _selectedStatuses.remove(status);
                    }
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _apply,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).scaffoldBackgroundColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Áp dụng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
      ),
    );
  }

  Widget _buildChoiceChip(String label, String value, String groupValue, ValueChanged<bool> onSelected) {
    final isSelected = value == groupValue;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(color: isSelected ? Theme.of(context).scaffoldBackgroundColor : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
      backgroundColor: Theme.of(context).dividerColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor),
      ),
      onSelected: onSelected,
    );
  }

  String _getStatusName(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.planned:
        return 'Lên kế hoạch';
      case ProjectStatus.inProgress:
        return 'Đang thực hiện';
      case ProjectStatus.completed:
        return 'Hoàn tất';
      case ProjectStatus.cancelled:
        return 'Đã hủy';
    }
  }
}
