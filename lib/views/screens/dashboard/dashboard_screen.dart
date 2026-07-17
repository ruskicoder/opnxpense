import 'package:flutter/material.dart';
import '../../../main.dart';
import '../../../models/project_models.dart';
import '../../widgets/dashboard/dashboard_balance_card.dart';
import '../../widgets/dashboard/dashboard_status_row.dart';
import '../../widgets/dashboard/dashboard_project_list.dart';
import '../../../services/app_localizations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  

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

  @override
  Widget build(BuildContext context) {
    double totalBudget = projectController.getTotalBudget();
    double totalSpent = projectController.getTotalSpent();
    double disputedAmount = projectController.getDisputedAmount();
    int activeProjects = projectController.projects
        .where(
          (p) =>
              p.status == ProjectStatus.inProgress ||
              p.status == ProjectStatus.planned,
        )
        .length;
    final failedOrdersList = projectController.getFailedOrders();
    final processingOrdersList = projectController.getProcessingOrders();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: projectController.refreshData,
          color: Theme.of(context).colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardBalanceCard(
                  totalSpent: totalSpent,
                  totalBudget: totalBudget,
                  disputedAmount: disputedAmount,
                ),
                const SizedBox(height: 16),
                DashboardStatusRow(
                  activeProjects: activeProjects,
                  failedOrders: failedOrdersList,
                  processingOrders: processingOrdersList,
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(AppLocalizations.tr('your_projects'), () {}),
                const SizedBox(height: 12),
                DashboardProjectList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        GestureDetector(
          onTap: onSeeAll,
          child: Text(
            AppLocalizations.tr('see_all'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary, 
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
