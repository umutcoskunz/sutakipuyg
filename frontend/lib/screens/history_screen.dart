import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/formatters.dart';
import '../providers/water_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WaterProvider>();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Geçmiş kayıtlar',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 16),
        ...provider.history.map(
          (item) => Card(
            child: ListTile(
              title: Text(formatDate(item.date)),
              subtitle: Text('${item.logCount} kayıt'),
              trailing: Text(formatMl(item.totalAmountMl)),
            ),
          ),
        ),
      ],
    );
  }
}
