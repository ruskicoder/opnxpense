import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../utils/app_format.dart';
import '../../../services/app_localizations.dart';

class AnalyticsCategoryList extends StatelessWidget {
  final List<MapEntry<String, double>> sortedCategories;
  final double totalSpent;
  final bool isAllProjectsMode;

  const AnalyticsCategoryList({
    super.key,
    required this.sortedCategories,
    required this.totalSpent,
    required this.isAllProjectsMode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            AppLocalizations.tr('by_category_title'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!isAllProjectsMode && sortedCategories.isNotEmpty) ...[
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: List.generate(sortedCategories.length, (i) {
                  final entry = sortedCategories[i];
                  final double percent = totalSpent > 0
                      ? (entry.value / totalSpent) * 100
                      : 0;
                  final List<Color> colors = [
                    Theme.of(context).colorScheme.error,
                    const Color(0xFF4D96FF),
                    const Color(0xFFFFD93D),
                    const Color(0xFF9C27B0),
                    const Color(0xFFFF9F1C),
                    const Color(0xFF00C9A7),
                    const Color(0xFFFF90B3),
                  ];
                  return PieChartSectionData(
                    color: colors[i % colors.length],
                    value: entry.value,
                    title: percent > 5 ? '${percent.round()}%' : '',
                    radius: 50,
                    titleStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        ...sortedCategories.asMap().entries.map((mapEntry) {
          final int index = mapEntry.key;
          final entry = mapEntry.value;
          final double percent =
              totalSpent > 0 ? (entry.value / totalSpent) : 0;
          final int percentInt = (percent * 100).round();

          final List<Color> colors = [
            Theme.of(context).colorScheme.error,
            const Color(0xFF4D96FF),
            const Color(0xFFFFD93D),
            const Color(0xFF9C27B0),
            const Color(0xFFFF9F1C),
            const Color(0xFF00C9A7),
            const Color(0xFFFF90B3),
          ];
          final color = colors[index % colors.length];

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                if (!isAllProjectsMode) ...[
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                SizedBox(
                  width: !isAllProjectsMode ? 100 : 100,
                  child: Text(
                    entry.key,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                if (isAllProjectsMode)
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 8,
                        backgroundColor: Theme.of(context).dividerColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      AppFormat.currency(entry.value),
                      style: TextStyle(
                        color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 40,
                  child: Text(
                    '$percentInt%',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }),
        if (sortedCategories.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              AppLocalizations.tr('no_category_data'),
              style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5)),
            ),
          ),
      ],
    );
  }
}
