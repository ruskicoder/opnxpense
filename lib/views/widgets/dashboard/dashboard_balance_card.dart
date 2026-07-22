import 'package:flutter/material.dart';
import 'dart:ui';
import '../../../main.dart';
import '../../screens/notifications/notifications_screen.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_localizations.dart';

class DashboardBalanceCard extends StatelessWidget {
  final double totalSpent;
  final double totalBudget;
  final double disputedAmount;

  const DashboardBalanceCard({
    super.key,
    required this.totalSpent,
    required this.totalBudget,
    required this.disputedAmount,
  });

  

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Color(0xFF38EF7D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.tr('hello'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ListenableBuilder(
                listenable: projectController,
                builder: (context, _) {
                  final unreadCount = projectController.notifications.where((n) => !n.isRead).length;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                          );
                        },
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.notifications_none, color: Theme.of(context).colorScheme.onSurface, size: 20),
                        ),
                      ),
                      if (unreadCount > 0)
                        Positioned(
                          top: -2,
                          right: -2,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.error,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              unreadCount > 9 ? '9+' : unreadCount.toString(),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            AppLocalizations.tr('total_spent_all_projects'),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8), fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            AppFormat.currency(totalSpent),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 34,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          if (disputedAmount > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    AppLocalizations.tr('pending_disputed').replaceAll('{amount}', AppFormat.currency(disputedAmount)),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.tr('out_of_budget').replaceAll('{total}', AppFormat.currency(totalBudget)),
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8), fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (totalBudget > 0)
                Text(
                  '${((totalSpent / totalBudget) * 100).toStringAsFixed(1)}%',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.bold),
                ),
            ],
          ),
          if (totalBudget > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (totalSpent / totalBudget).clamp(0.0, 1.0),
                backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  (totalSpent / totalBudget) > 0.9 ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurface,
                ),
                minHeight: 6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
