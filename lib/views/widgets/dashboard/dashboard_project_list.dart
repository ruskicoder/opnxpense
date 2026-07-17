import 'package:flutter/material.dart';
import '../../../../main.dart';
import '../../../../models/project_models.dart';
import '../../widgets/project_icon.dart';
import '../../screens/projects/project_detail_screen.dart';
import '../../../utils/app_format.dart';
import '../../../../services/app_localizations.dart';

class DashboardProjectList extends StatelessWidget {
  const DashboardProjectList({super.key});

  

  @override
  Widget build(BuildContext context) {
    if (projectController.projects.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(
          child: Text(
            AppLocalizations.tr('no_projects_yet'),
            style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: projectController.projects.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final project = projectController.projects[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProjectDetailScreen(projectId: project.id),
              ),
            );
          },
          child: _buildProjectCard(context, project),
        );
      },
    );
  }

  Widget _buildProjectCard(BuildContext context, Project project) {
    var orders = projectController.getOrdersForProject(project.id);
    double spent = orders
        .where((o) => projectController.isOrderValidSpent(o))
        .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
    double processing = orders
        .where((o) => projectController.isOrderProcessing(o))
        .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
    double disputed = orders
        .where((o) => projectController.isOrderDisputed(o))
        .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
    double remaining = project.budget - (spent + processing + disputed);
    double progress = project.budget > 0
        ? ((spent + processing + disputed) / project.budget).clamp(0.0, 1.0)
        : 0.0;

    bool isOverBudget = remaining < 0;
    bool isAlmostOverBudget = remaining >= 0 && progress >= 0.8;
    bool isClosed =
        project.status == ProjectStatus.completed ||
        project.status == ProjectStatus.cancelled;

    String badgeText = AppLocalizations.tr('active');
    Color badgeBgColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.1);

    Color badgeTextColor = Theme.of(context).colorScheme.primary;

    if (isClosed) {
      badgeText = AppLocalizations.tr('closed');
      badgeBgColor = Theme.of(context).dividerColor;
      badgeTextColor = (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5);
    } else if (isOverBudget) {
      badgeText = AppLocalizations.tr('over_budget');
      badgeBgColor = Theme.of(context).colorScheme.error.withValues(alpha: 0.1);
      badgeTextColor = Theme.of(context).colorScheme.error;
    } else if (isAlmostOverBudget) {
      badgeText = AppLocalizations.tr('almost_over_budget');
      badgeBgColor = const Color(0xFFF59E0B).withValues(alpha: 0.1);
      badgeTextColor = const Color(0xFFF59E0B);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    ProjectIcon(
                      type: project.type,
                      status: project.status,
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        project.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.tr('project_order_count_desc')
                .replaceAll('{count}', orders.length.toString())
                .replaceAll('{desc}', project.description?.isNotEmpty == true ? project.description! : AppLocalizations.tr('personal')),
            style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5), fontSize: 13),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Theme.of(context).dividerColor,
              color: isOverBudget
                  ? Theme.of(context).colorScheme.error
                  : (isAlmostOverBudget
                        ? const Color(0xFFF59E0B)
                        : Theme.of(context).colorScheme.primary),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${AppLocalizations.tr('spent')}: ${AppFormat.currency(spent)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    '${AppLocalizations.tr('processing')}: ${AppFormat.currency(processing)}',
                    style: TextStyle(
                      color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withValues(alpha: 0.5),
                      fontSize: 13,
                    ),
                  ),
                  if (disputed > 0)
                    Text(
                      '${AppLocalizations.tr('disputed')}: ${AppFormat.currency(disputed)}',
                      style: TextStyle(
                        color: const Color(0xFFEF4444),
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${AppFormat.currency(remaining.abs())} ${remaining < 0 ? AppLocalizations.tr('over_suffix') : AppLocalizations.tr('remaining_suffix')}',
                    style: TextStyle(
                      color: isOverBudget
                          ? Theme.of(context).colorScheme.error
                          : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
