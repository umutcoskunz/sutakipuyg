import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';
import '../models/user_model.dart';
import '../models/water_log_model.dart';

class WaterProgressCard extends StatelessWidget {
  const WaterProgressCard({
    super.key,
    required this.summary,
    required this.user,
  });

  final DailyWaterSummary summary;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final progress = user.dailyGoalMl == 0
        ? 0.0
        : (summary.totalAmountMl / user.dailyGoalMl).clamp(0, 1).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bugünkü su takibi',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              '${formatMl(summary.totalAmountMl)} / ${formatMl(user.dailyGoalMl)}',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              minHeight: 14,
              borderRadius: BorderRadius.circular(16),
            ),
            const SizedBox(height: 12),
            Text('Hedefin %${summary.percentage} tamamlandı'),
          ],
        ),
      ),
    );
  }
}
