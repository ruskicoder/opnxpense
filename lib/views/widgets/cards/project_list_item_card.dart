import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../models/project_models.dart';
import '../../../utils/app_format.dart';
import '../../screens/projects/edit_project_screen.dart';
import '../../../services/app_localizations.dart';
import '../../../utils/status_helpers.dart';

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

  String _getStatusText(BuildContext context, ProjectStatus status) {
    return projectStatusToString(status).toUpperCase();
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

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark
        ? [
            Colors.white.withValues(alpha: 0.07),
            Colors.white.withValues(alpha: 0.02),
          ]
        : [
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.55),
          ];

    final borderGlow = Border.all(
      color: isDark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.white.withValues(alpha: 0.5),
      width: 1.2,
    );

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(20),
              border: borderGlow,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                )
              ],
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
                      AppLocalizations.tr(context, 'project_id_label'),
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
                      _getStatusText(context, project.status),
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
          Text(AppLocalizations.tr(context, 'budget_used_label'), style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 11)),
          const SizedBox(height: 4),
          Row(
            children: [
              Flexible(
                child: Text(
                  AppFormat.compactCurrency(spent + processing + disputed),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Flexible(
                child: Text(
                  ' / ${AppFormat.compactCurrency(project.budget)}',
                  style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 14, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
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
        ),
      ),
    );
  }
}
