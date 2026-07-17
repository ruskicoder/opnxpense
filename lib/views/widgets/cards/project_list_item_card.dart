import 'package:flutter/material.dart';
import '../../../models/project_models.dart';
import '../../../utils/app_format.dart';
import '../../screens/projects/edit_project_screen.dart';

class ProjectListItemCard extends StatelessWidget {
  final Project project;
  final int orderCount;
  final double spent;
  final double processing;
  final double disputed;
  final double failed;
  final bool isSelected;
  final ValueChanged<bool?>? onSelectChanged;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const ProjectListItemCard({
    super.key,
    required this.project,
    required this.orderCount,
    required this.spent,
    required this.processing,
    required this.disputed,
    required this.failed,
    this.isSelected = false,
    this.onSelectChanged,
    this.onDelete,
    this.onTap,
  });

  Color _getStatusColor(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.planned:
        return const Color(0xFFF59E0B);
      case ProjectStatus.inProgress:
        return const Color(0xFF11998E);
      case ProjectStatus.completed:
        return const Color(0xFF10B981);
      case ProjectStatus.cancelled:
        return const Color(0xFFEF4444);
    }
  }

  String _getStatusText(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.planned:
        return 'KẾ HOẠCH';
      case ProjectStatus.inProgress:
        return 'ĐANG CHẠY';
      case ProjectStatus.completed:
        return 'HOÀN THÀNH';
      case ProjectStatus.cancelled:
        return 'ĐÃ HỦY';
    }
  }


  @override
  Widget build(BuildContext context) {
    double progressPct = project.budget > 0
        ? ((spent + processing + disputed) / project.budget)
        : 0.0;

    Color progressColor = Theme.of(context).colorScheme.primary; // Primary green
    if (progressPct > 1.0) {
      progressColor = Theme.of(context).colorScheme.error; // Red
    } else if (progressPct >= 0.8) {
      progressColor = const Color(0xFFF59E0B); // Amber
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.folder_outlined, color: Theme.of(context).colorScheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PROJECT ID',
                      style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                    Text(
                      '#${project.id.toUpperCase().substring(0, 8)}',
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditProjectScreen(projectId: project.id),
                          ),
                        );
                      },
                      child: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), size: 20),
                    ),
                    if (onDelete != null) ...[
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: onDelete,
                        child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error, size: 20),
                      ),
                    ],
                    if (onSelectChanged != null) ...[
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 20,
                        height: 20,
                      child: Checkbox(
                        value: isSelected,
                        onChanged: onSelectChanged,
                        activeColor: Theme.of(context).colorScheme.primary,
                        checkColor: Theme.of(context).scaffoldBackgroundColor,
                        side: BorderSide(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(project.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _getStatusColor(project.status).withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      project.status == ProjectStatus.inProgress ? Icons.circle : Icons.schedule,
                      color: _getStatusColor(project.status),
                      size: 8,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _getStatusText(project.status),
                      style: TextStyle(
                        color: _getStatusColor(project.status),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormat.compactCurrency(project.budget),
                    style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    project.name,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Theme.of(context).dividerColor, height: 1),
          const SizedBox(height: 12),
          Text('Budget Used', style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 11)),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                AppFormat.compactCurrency(spent + processing + disputed),
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w800),
              ),
              Text(
                ' / ${AppFormat.compactCurrency(project.budget)}',
                style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progressPct,
              backgroundColor: Theme.of(context).dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    ),
  );
  }
}
