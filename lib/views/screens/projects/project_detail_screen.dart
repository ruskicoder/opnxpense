import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../widgets/cards/order_list_card.dart';
import '../../widgets/projects/project_statistics_card.dart';
import '../../widgets/projects/project_detail_bottom_bar.dart';
import '../../widgets/orders/modals/order_filter_bottom_sheet.dart';
import '../orders/create_order_screen.dart';
import '../../../services/app_localizations.dart';

import 'edit_project_screen.dart';
import '../../widgets/banners/snackbar_banner.dart';

class ProjectDetailScreen extends StatefulWidget {
  final String projectId;
  const ProjectDetailScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  

  OrderFilterCriteria _filterCriteria = OrderFilterCriteria();
  bool _isSearching = false;
  String _searchQuery = '';
  final Set<String> _selectedOrderIds = {};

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

  Map<String, List<Order>> get _groupedOrders {
    var list = projectController.getOrdersForProject(widget.projectId);

    if (_filterCriteria.supplier != null) {
      list = list.where((o) => o.supplier == _filterCriteria.supplier).toList();
    }

    if (_filterCriteria.statuses.isNotEmpty) {
      list = list.where((o) => _filterCriteria.statuses.contains(o.orderStatus)).toList();
    }

    if (_filterCriteria.dateRange != 'all') {
      final now = DateTime.now();
      list = list.where((o) {
        if (_filterCriteria.dateRange == 'today') {
          return o.orderDate.year == now.year && o.orderDate.month == now.month && o.orderDate.day == now.day;
        } else if (_filterCriteria.dateRange == 'week') {
          return now.difference(o.orderDate).inDays <= 7;
        } else if (_filterCriteria.dateRange == 'month') {
          return o.orderDate.year == now.year && o.orderDate.month == now.month;
        }
        return true;
      }).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list.where((o) => o.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    list.sort((a, b) {
      if (_filterCriteria.sortBy == 'newest') {
        return b.orderDate.compareTo(a.orderDate);
      } else if (_filterCriteria.sortBy == 'oldest') {
        return a.orderDate.compareTo(b.orderDate);
      } else if (_filterCriteria.sortBy == 'highest_amount') {
        return b.totalAmount.compareTo(a.totalAmount);
      } else if (_filterCriteria.sortBy == 'lowest_amount') {
        return a.totalAmount.compareTo(b.totalAmount);
      }
      return 0;
    });

    final map = <String, List<Order>>{};
    for (var o in list) {
      final dateStr = DateFormat('dd/MM/yyyy').format(o.orderDate);
      if (!map.containsKey(dateStr)) {
        map[dateStr] = [];
      }
      map[dateStr]!.add(o);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final project = projectController.projects.firstWhere(
      (p) => p.id == widget.projectId,
      orElse: () => Project(
        id: '',
        name: AppLocalizations.tr('not_found'),
        budget: 0,
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      ),
    );

    if (project.id.isEmpty) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(AppLocalizations.tr('error'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        ),
        body: Center(
          child: Text(
            AppLocalizations.tr('not_found'),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
      );
    }

    final allOrders = projectController.getOrdersForProject(project.id);
    final totalSpent = allOrders
        .where((o) => projectController.isOrderValidSpent(o))
        .fold(0.0, (sum, order) => sum + projectController.getOrderAmountInDefaultCurrency(order));
    final processingAmount = allOrders
        .where((o) => projectController.isOrderProcessing(o))
        .fold(0.0, (sum, order) => sum + projectController.getOrderAmountInDefaultCurrency(order));
    final disputedAmount = allOrders
        .where((o) => projectController.isOrderDisputed(o))
        .fold(0.0, (sum, order) => sum + projectController.getOrderAmountInDefaultCurrency(order));
    final remainingBudget =
        project.budget - (totalSpent + processingAmount + disputedAmount);
    final progress = project.budget > 0
        ? ((totalSpent + processingAmount + disputedAmount) / project.budget)
              .clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 16.0,
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
                      ),
                      const SizedBox(width: 16),
                  Expanded(
                    child: _isSearching
                        ? TextField(
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText: AppLocalizations.tr('search_order'),
                              border: InputBorder.none,
                              hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
                            ),
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 16),
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.name,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              Text(
                                '${allOrders.length} ${AppLocalizations.tr('order')}',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (!_isSearching) ...[
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProjectScreen(projectId: project.id),
                        ),
                      ),
                      child: Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.onSurface),
                    ),
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () async {
                        final isWarning = project.status != ProjectStatus.completed && project.status != ProjectStatus.cancelled;
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: Theme.of(context).cardColor,
                            title: Text(isWarning ? '${AppLocalizations.tr('warning')}: ${AppLocalizations.tr('delete_project')}' : AppLocalizations.tr('delete_project'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                            content: Text(
                              AppLocalizations.tr('delete_project_confirm'), 
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))
                            ),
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
                              Navigator.pop(context);
                              TopBanner.show(context, AppLocalizations.tr('project_deleted'));
                            }
                        }
                      },
                      child: const Icon(Icons.delete_outline, color: Colors.red),
                    ),
                    const SizedBox(width: 16),
                  ],
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_isSearching) {
                          _isSearching = false;
                          _searchQuery = '';
                        } else {
                          _isSearching = true;
                        }
                      });
                    },
                    child: Icon(
                      _isSearching ? Icons.close : Icons.search,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                onRefresh: projectController.refreshData,
                color: const Color(0xFF11998E),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    ProjectStatisticsCard(
                      totalSpent: totalSpent,
                      processingAmount: processingAmount,
                      disputedAmount: disputedAmount,
                      remainingBudget: remainingBudget,
                      progress: progress,
                    ),
                    const SizedBox(height: 24),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.tr('orders_list'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            final result = await showModalBottomSheet<OrderFilterCriteria>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => Padding(
                                padding: EdgeInsets.only(
                                  bottom: MediaQuery.of(context).viewInsets.bottom,
                                ),
                                child: OrderFilterBottomSheet(
                                  initialCriteria: _filterCriteria,
                                  showProjectFilter: false,
                                ),
                              ),
                            );
                            if (result != null) {
                              setState(() {
                                _filterCriteria = result;
                              });
                            }
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Theme.of(context).dividerColor,
                              borderRadius: BorderRadius.circular(20),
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
                    const SizedBox(height: 16),

                    Builder(
                      builder: (context) {
                        final groupedOrders = _groupedOrders;
                        final totalFiltered = groupedOrders.values.fold<int>(
                          0,
                          (sum, list) => sum + list.length,
                        );

                        if (totalFiltered == 0) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(
                              child: Text(
                                AppLocalizations.tr('no_orders'),
                                style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54)),
                              ),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: groupedOrders.keys.length,
                          itemBuilder: (context, index) {
                            final dateStr = groupedOrders.keys.elementAt(index);
                            final ordersInDate = groupedOrders[dateStr]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12.0,
                                    horizontal: 4.0,
                                  ),
                                  child: Text(
                                    dateStr,
                                    style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                ...ordersInDate.map((order) {
                                  final itemCount = projectController
                                      .getItemsForOrder(order.id)
                                      .length;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 8.0),
                                    child: OrderListCard(
                                      order: order,
                                      itemCount: itemCount,
                                      isSelected: _selectedOrderIds.contains(order.id),
                                      onSelectChanged: (val) {
                                        setState(() {
                                          if (val == true) {
                                            _selectedOrderIds.add(order.id);
                                          } else {
                                            _selectedOrderIds.remove(order.id);
                                          }
                                        });
                                      },
                                      onDelete: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (context) => AlertDialog(
                                            backgroundColor: Theme.of(context).cardColor,
                                            title: Text(AppLocalizations.tr('delete'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                            content: Text(AppLocalizations.tr('delete_confirm'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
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
                                          projectController.deleteOrder(order.id);
                                        }
                                      },
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            ),
              ],
            ),
          
          if (_selectedOrderIds.isNotEmpty)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.tr('selected_count').replaceAll('{}', '${_selectedOrderIds.length}'),
                      style: TextStyle(color: Theme.of(context).scaffoldBackgroundColor, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedOrderIds.clear();
                            });
                          },
                          child: Icon(Icons.close, color: Theme.of(context).scaffoldBackgroundColor),
                        ),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: Theme.of(context).cardColor,
                                title: Text(AppLocalizations.tr('delete'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                content: Text('${AppLocalizations.tr('selected_count').replaceAll('{}', '${_selectedOrderIds.length}')}. ${AppLocalizations.tr('delete_confirm')}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppLocalizations.tr('cancel'), style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7)))),
                                  TextButton(onPressed: () => Navigator.pop(context, true), child: Text(AppLocalizations.tr('delete'), style: TextStyle(color: Theme.of(context).colorScheme.error))),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              for (var id in _selectedOrderIds) {
                                projectController.deleteOrder(id);
                              }
                              setState(() {
                                _selectedOrderIds.clear();
                              });
                            }
                          },
                          child: Icon(Icons.delete_outline, color: Theme.of(context).scaffoldBackgroundColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ProjectDetailBottomBar(
        onCreateOrder: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => CreateOrderScreen(projectId: project.id),
          );
        },
      ),
    );
  }
}
