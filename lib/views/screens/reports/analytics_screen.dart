import 'package:flutter/material.dart';

import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../../services/app_localizations.dart';
import '../../widgets/reports/analytics_filter_tabs.dart';
import '../../widgets/reports/analytics_chart_section.dart';
import '../../widgets/reports/analytics_category_list.dart';
import '../../widgets/reports/analytics_failed_orders.dart';
import '../../../utils/ui_helpers.dart';
import '../../../utils/app_format.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  
  String? _selectedProjectId;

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

  List<Order> _getFilteredOrders() {
    var list = projectController.orders;
    if (_selectedProjectId != null) {
      list = list.where((o) => o.projectId == _selectedProjectId).toList();
    }
    return list;
  }

  List<double> _getMonthlyTotals(List<Order> orders) {
    final now = DateTime.now();
    List<double> totals = List.filled(5, 0.0);

    for (var order in orders) {
      int monthDiff =
          (now.year - order.orderDate.year) * 12 +
          now.month -
          order.orderDate.month;
      final double amt = projectController.getOrderAmountInDefaultCurrency(order);
      if (monthDiff < 0) {
        totals[4] += amt;
      } else if (monthDiff < 5) {
        totals[4 - monthDiff] += amt;
      }
    }
    return totals;
  }

  List<double> _getProjectTotals(List<Order> orders) {
    List<double> totals = List.filled(projectController.projects.length, 0.0);
    for (var order in orders) {
      int idx = projectController.projects.indexWhere(
        (p) => p.id == order.projectId,
      );
      if (idx >= 0) {
        totals[idx] += projectController.getOrderAmountInDefaultCurrency(order);
      }
    }
    return totals;
  }

  Map<String, double> _getCategoryTotals(List<Order> orders) {
    Map<String, double> catTotals = {};
    for (var order in orders) {
      final type = order.goodsType.isNotEmpty ? order.goodsType : AppLocalizations.tr('other');
      catTotals[type] = (catTotals[type] ?? 0.0) + projectController.getOrderAmountInDefaultCurrency(order);
    }
    return catTotals;
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _getFilteredOrders();
    final validOrders = filteredOrders
        .where((o) => projectController.isOrderValidSpent(o))
        .toList();
    final bool isAllProjectsMode = _selectedProjectId == null;
    final List<double> chartData = isAllProjectsMode
        ? _getProjectTotals(validOrders)
        : _getMonthlyTotals(validOrders);
    final double grandTotal = validOrders.fold(
      0.0,
      (sum, o) => sum + projectController.getOrderAmountInDefaultCurrency(o),
    );

    double maxVal = 0;
    int maxIdx = 0;
    for (int i = 0; i < chartData.length; i++) {
      if (chartData[i] > maxVal) {
        maxVal = chartData[i];
        maxIdx = i;
      }
    }

    final String chartTitle = isAllProjectsMode
        ? AppLocalizations.tr('spending_by_project')
        : AppLocalizations.tr('spending_by_month');
    final String chartSummaryText;
    if (maxVal > 0) {
      if (isAllProjectsMode && projectController.projects.isNotEmpty) {
        final projName = projectController.projects[maxIdx].name;
        chartSummaryText = AppLocalizations.tr('highest_spending_project_desc')
            .replaceAll('{projName}', projName)
            .replaceAll('{amount}', AppFormat.currency(maxVal));
      } else {
        final monthInt = (DateTime.now().month - 4 + maxIdx - 1) % 12 + 1;
        chartSummaryText = AppLocalizations.tr('highest_spending_month_desc')
            .replaceAll('{month}', monthInt.toString())
            .replaceAll('{amount}', AppFormat.currency(maxVal));
      }
    } else {
      chartSummaryText = AppLocalizations.tr('no_spending_data_yet');
    }

    final categoryTotals = _getCategoryTotals(validOrders);
    final totalSpent = categoryTotals.values.fold(0.0, (a, b) => a + b);
    var sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final failedOrders = filteredOrders
        .where(
          (o) =>
              o.paymentStatus == PaymentStatus.failed ||
              o.orderStatus == OrderStatus.failed,
        )
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.tr('reports_title'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            AppUI.showToast(context, AppLocalizations.tr('generating_report_download'), type: ToastType.info);
                          },
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Theme.of(context).dividerColor),
                            ),
                            child: Icon(Icons.download_outlined, color: Theme.of(context).colorScheme.onSurface, size: 22),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              AnalyticsFilterTabs(
                selectedProjectId: _selectedProjectId,
                onProjectSelected: (id) => setState(() => _selectedProjectId = id),
              ),
              const SizedBox(height: 10),
              AnalyticsChartSection(
                grandTotal: grandTotal,
                chartTitle: chartTitle,
                chartSummaryText: chartSummaryText,
                chartData: chartData,
                maxVal: maxVal,
                maxIdx: maxIdx,
                isAllProjectsMode: isAllProjectsMode,
              ),

              const SizedBox(height: 32),

              AnalyticsCategoryList(
                sortedCategories: sortedCategories,
                totalSpent: totalSpent,
                isAllProjectsMode: isAllProjectsMode,
              ),

              const SizedBox(height: 32),

              AnalyticsFailedOrders(failedOrders: failedOrders),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
