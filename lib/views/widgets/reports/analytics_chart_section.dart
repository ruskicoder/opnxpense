import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../main.dart';
import '../../../utils/app_format.dart';
import '../../../../services/app_localizations.dart';

class AnalyticsChartSection extends StatefulWidget {
  final double grandTotal;
  final String chartTitle;
  final String chartSummaryText;
  final List<double> chartData;
  final double maxVal;
  final int maxIdx;
  final bool isAllProjectsMode;

  const AnalyticsChartSection({
    super.key,
    required this.grandTotal,
    required this.chartTitle,
    required this.chartSummaryText,
    required this.chartData,
    required this.maxVal,
    required this.maxIdx,
    required this.isAllProjectsMode,
  });

  @override
  State<AnalyticsChartSection> createState() => _AnalyticsChartSectionState();
}

class _AnalyticsChartSectionState extends State<AnalyticsChartSection> {
  

  bool isTrend = true;

  Widget _buildTab(String text, bool isTrendTab) {
    bool isSelected = isTrend == isTrendTab;
    return GestureDetector(
      onTap: () {
        setState(() {
          isTrend = isTrendTab;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.7),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Theme.of(context).colorScheme.primary, const Color(0xFF38EF7D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.tr('grand_total'),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppFormat.currency(widget.grandTotal),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.chartTitle,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (widget.isAllProjectsMode)
                Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    _buildTab('Xu hướng', true),
                    _buildTab('Phân bổ', false),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: SizedBox(
            height: 250,
            child: (!widget.isAllProjectsMode || isTrend) 
              ? LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: widget.chartData.isEmpty ? 0 : (widget.chartData.length - 1).toDouble(),
                    minY: 0,
                    maxY: widget.maxVal > 0 ? widget.maxVal * 1.2 : 100,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) =>
                          FlLine(color: Theme.of(context).dividerColor, strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: 1,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            final int idx = value.toInt();
                            if (idx < 0 || idx >= widget.chartData.length) {
                              return const SizedBox.shrink();
                            }
                            final isMax = idx == widget.maxIdx;

                            String labelText;
                            if (widget.isAllProjectsMode &&
                                projectController.projects.isNotEmpty) {
                              final projName = projectController.projects[idx].name;
                              labelText = projName.length > 8
                                  ? '${projName.substring(0, 7)}..'
                                  : projName;
                            } else {
                              final currentMonth = DateTime.now().month;
                              final monthInt =
                                  (currentMonth - 4 + idx - 1) % 12 + 1;
                              labelText = 'T$monthInt';
                            }

                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                labelText,
                                style: TextStyle(
                                  color: isMax
                                      ? Theme.of(context).colorScheme.primary
                                      : (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                                  fontSize: 11,
                                  fontWeight: isMax
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            if (value == 0 || value == meta.max) {
                              return const SizedBox.shrink();
                            }
                            return Text(
                              NumberFormat.compact(
                                locale: 'vi_VN',
                              ).format(value),
                              style: TextStyle(
                                color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5),
                                fontSize: 10,
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    lineTouchData: LineTouchData(
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => Theme.of(context).cardColor,
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            return LineTooltipItem(
                              AppFormat.currency(spot.y),
                              TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(widget.chartData.length, (index) => FlSpot(index.toDouble(), widget.chartData[index])),
                        isCurved: false,
                        color: Theme.of(context).colorScheme.primary,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            if (index == widget.maxIdx) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: Theme.of(context).colorScheme.primary,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              );
                            }
                            return FlDotCirclePainter(radius: 0, color: Colors.transparent, strokeWidth: 0);
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                              Theme.of(context).colorScheme.primary.withValues(alpha: 0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 50,
                    pieTouchData: PieTouchData(enabled: true),
                    sections: List.generate(widget.chartData.length, (i) {
                      final isMax = i == widget.maxIdx;
                      final double value = widget.chartData[i];
                      
                      String labelText = '';
                      if (widget.isAllProjectsMode && projectController.projects.isNotEmpty) {
                        final projName = projectController.projects[i].name;
                        labelText = projName.length > 8 ? '${projName.substring(0, 7)}..' : projName;
                      } else {
                        final currentMonth = DateTime.now().month;
                        final monthInt = (currentMonth - 4 + i - 1) % 12 + 1;
                        labelText = 'T$monthInt';
                      }

                      final List<Color> colors = [
                        Theme.of(context).colorScheme.primary,
                        Colors.blue,
                        Colors.orange,
                        Colors.purple,
                        Colors.red,
                        Colors.teal,
                        Colors.pink,
                        Colors.amber,
                        Colors.indigo,
                        Colors.cyan,
                      ];

                      return PieChartSectionData(
                        color: colors[i % colors.length],
                        value: value > 0 ? value : 0.0001, // Prevent crash on zero
                        title: value > 0 ? labelText : '',
                        radius: isMax ? 60.0 : 50.0,
                        titleStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 2)],
                        ),
                      );
                    }),
                  ),
                ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 12.0,
          ),
          child: Text(
            widget.chartSummaryText,
            style: TextStyle(color: (Theme.of(context).textTheme.bodyMedium?.color ?? Theme.of(context).colorScheme.onSurface).withValues(alpha: 0.5), fontSize: 13),
          ),
        ),
      ],
    );
  }
}
