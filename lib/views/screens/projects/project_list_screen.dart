import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../widgets/cards/project_list_item_card.dart';
import '../../widgets/projects/modals/project_filter_bottom_sheet.dart';
import '../../widgets/banners/snackbar_banner.dart';
import 'project_detail_screen.dart';
import '../../../services/app_localizations.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  

  ProjectFilterCriteria _filterCriteria = ProjectFilterCriteria();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    projectController.addListener(_updateUI);
  }

  @override
  void dispose() {
    projectController.removeListener(_updateUI);
    super.dispose();
  }

  void _updateUI() {
    if (mounted) setState(() {});
  }

  List<Project> get _filteredProjects {
    var list = projectController.projects;

    if (_searchQuery.isNotEmpty) {
      list = list
          .where(
            (p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    if (_filterCriteria.statuses.isNotEmpty) {
      list = list.where((p) => _filterCriteria.statuses.contains(p.status)).toList();
    }

    list.sort((a, b) {
      if (_filterCriteria.sortBy == 'newest') {
        return b.startDate.compareTo(a.startDate);
      } else if (_filterCriteria.sortBy == 'oldest') {
        return a.startDate.compareTo(b.startDate);
      } else if (_filterCriteria.sortBy == 'highest_budget') {
        return b.budget.compareTo(a.budget);
      } else if (_filterCriteria.sortBy == 'lowest_budget') {
        return a.budget.compareTo(b.budget);
      } else if (_filterCriteria.sortBy == 'name_asc') {
        return a.name.compareTo(b.name);
      }
      return 0;
    });

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                AppLocalizations.tr('projects_list'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 24),

              // SEARCH BAR
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: TextField(
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.tr('search_project'),
                    hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
                    prefixIcon: Icon(Icons.search_rounded, color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                ),
              ),
              const SizedBox(height: 20),

              // FILTER & SORT ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_filteredProjects.length} ${AppLocalizations.tr('project')}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      final result = await showModalBottomSheet<ProjectFilterCriteria>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => Padding(
                          padding: EdgeInsets.only(
                            bottom: MediaQuery.of(context).viewInsets.bottom,
                          ),
                          child: ProjectFilterBottomSheet(
                            initialCriteria: _filterCriteria,
                          ),
                        ),
                      );
                      if (result != null) {
                        setState(() {
                          _filterCriteria = result;
                        });
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).dividerColor),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.filter_list, size: 18, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)),
                          SizedBox(width: 8),
                          Text(
                            AppLocalizations.tr('filter_sort'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // PROJECT LIST
              Expanded(
                child: RefreshIndicator(
                  onRefresh: projectController.refreshData,
                  color: const Color(0xFF11998E),
                  child: _filteredProjects.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(height: 100),
                            Center(
                              child: Text(
                                AppLocalizations.tr('no_projects'),
                                style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 16),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          itemCount: _filteredProjects.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 16),
                          padding: const EdgeInsets.only(bottom: 20),
                          itemBuilder: (context, index) {
                            final project = _filteredProjects[index];
                            final orders = projectController.getOrdersForProject(
                              project.id,
                            );
                            final spent = orders
                                .where(
                                  (o) => projectController.isOrderValidSpent(o),
                                )
                                .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
                            final processing = orders
                                .where(
                                  (o) => projectController.isOrderProcessing(o),
                                )
                                .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
                            final disputed = orders
                                .where(
                                  (o) => projectController.isOrderDisputed(o),
                                )
                                .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
                            final failed = orders
                                .where(
                                  (o) => o.paymentStatus == PaymentStatus.failed || o.orderStatus == OrderStatus.failed,
                                )
                                .fold(0.0, (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o));
                            return ProjectListItemCard(
                              project: project,
                              orderCount: orders.length,
                              spent: spent,
                              processing: processing,
                              disputed: disputed,
                              failed: failed,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProjectDetailScreen(projectId: project.id),
                                  ),
                                );
                              },
                              onDelete: (project.status == ProjectStatus.completed || project.status == ProjectStatus.cancelled) ? () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: Theme.of(context).cardColor,
                                    title: Text(AppLocalizations.tr('delete_project'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                    content: Text(AppLocalizations.tr('delete_project_confirm'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: Text(AppLocalizations.tr('cancel'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: Text(AppLocalizations.tr('delete'), style: TextStyle(color: Theme.of(context).colorScheme.error)),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await projectController.deleteProject(project.id);
                                  if (context.mounted) {
                                    TopBanner.show(context, AppLocalizations.tr('project_deleted'));
                                  }
                                }
                              } : null,
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
