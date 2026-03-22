import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';

class QuickAddButtons extends StatelessWidget {
  const QuickAddButtons({
    super.key,
    required this.onSelect,
    required this.selectedAmount,
  });

  final ValueChanged<int> onSelect;
  final int? selectedAmount;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: AppConstants.quickAddOptions
          .map(
            (item) => FilledButton.tonal(
              onPressed: () => onSelect(item),
              style: FilledButton.styleFrom(
                backgroundColor: selectedAmount == item
                    ? Theme.of(context).colorScheme.primary
                    : const Color(0xFFD7EEF7),
                foregroundColor: selectedAmount == item
                    ? Colors.white
                    : const Color(0xFF2B5876),
              ),
              child: Text('$item ml'),
            ),
          )
          .toList(),
    );
  }
}
