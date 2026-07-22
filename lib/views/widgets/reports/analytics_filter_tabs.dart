import 'package:flutter/material.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../../../services/app_localizations.dart';

class AnalyticsFilterTabs extends StatelessWidget {
  final String? selectedProjectId;
  final ValueChanged<String?> onProjectSelected;

  const AnalyticsFilterTabs({
    super.key,
    required this.selectedProjectId,
    required this.onProjectSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onProjectSelected(null),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: selectedProjectId == null
                    ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                    : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selectedProjectId == null ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor
                ),
              ),
              child: Text(
                AppLocalizations.tr('all_projects_option'),
                style: TextStyle(
                  color: selectedProjectId == null
                      ? Theme.of(context).colorScheme.primary
                      : (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                  fontWeight: selectedProjectId == null
                      ? FontWeight.w700
                      : FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ...projectController.projects
              .where(
                (p) =>
                    p.status == ProjectStatus.inProgress ||
                    p.status == ProjectStatus.planned,
              )
              .map((proj) {
            final isSelected = selectedProjectId == proj.id;
            return Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: GestureDetector(
                onTap: () => onProjectSelected(proj.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
                        : Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).dividerColor
                    ),
                  ),
                  child: Text(
                    proj.name,
                    style: TextStyle(
                      color: isSelected ? Theme.of(context).colorScheme.primary : (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
