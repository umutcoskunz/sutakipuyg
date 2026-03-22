import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/formatters.dart';
import '../providers/water_provider.dart';
import '../widgets/stat_card.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context
        .watch<WaterProvider>()
        .history
        .take(7)
        .toList()
        .reversed
        .toList();
    final average = history.isEmpty
        ? 0
        : (history.fold<int>(0, (sum, item) => sum + item.totalAmountMl) /
                  history.length)
              .round();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'İstatistikler',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        StatCard(title: 'Haftalık ortalama', value: formatMl(average)),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  barGroups: history
                      .asMap()
                      .entries
                      .map(
                        (entry) => BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: entry.value.totalAmountMl.toDouble(),
                              width: 18,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
