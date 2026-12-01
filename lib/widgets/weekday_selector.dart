import 'package:flutter/material.dart';

class WeekdaySelector extends StatelessWidget {
  final Set<int> selectedDays;
  final ValueChanged<int> onDayTap;

  const WeekdaySelector({
    super.key,
    required this.selectedDays,
    required this.onDayTap,
  });

  static const List<String> weekDays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: List.generate(7, (index) {
        final day = index + 1;
        final isSelected = selectedDays.contains(day);

        return ChoiceChip(
          label: Text(weekDays[index]),
          selected: isSelected,
          onSelected: (_) => onDayTap(day),
        );
      }),
    );
  }
}
