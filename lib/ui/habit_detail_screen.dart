import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import 'edit_habit_screen.dart';

class HabitDetailScreen extends StatelessWidget {
  final HabitModel habit;

  const HabitDetailScreen({super.key, required this.habit});

  static const List<String> weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  void _deleteHabit(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Habit?'),
          content: Text('Are you sure you want to delete "${habit.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                habitProvider.deleteHabit(habit.id);
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  IconData _categoryIcon() {
    switch (habit.categoryId.toLowerCase()) {
      case 'health':
        return Icons.favorite_outline;
      case 'study':
        return Icons.menu_book_outlined;
      case 'fitness':
        return Icons.fitness_center;
      case 'personal':
        return Icons.person_outline;
      default:
        return Icons.category_outlined;
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final streak = habitProvider.calculateCurrentStreak(habit);

    final completions = [...habit.completions]
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Habit Details'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Habit header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: colors.surface,
                  child: Icon(_categoryIcon(), size: 30, color: colors.primary),
                ),
                const SizedBox(height: 16),
                Text(
                  habit.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  habit.categoryId,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                if (habit.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    habit.description,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Statistics
          Text(
            'Your Progress',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _statCard(
                  context,
                  Icons.local_fire_department_outlined,
                  '$streak',
                  'Day streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statCard(
                  context,
                  Icons.check_circle_outline,
                  '${habit.completions.length}',
                  'Completions',
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Weekly schedule
          Text(
            'Weekly Schedule',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 0,
            color: colors.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (index) {
                  final day = index + 1;
                  final selected = habit.plannedDays.contains(day);

                  return Column(
                    children: [
                      Text(weekdays[index], style: theme.textTheme.labelSmall),
                      const SizedBox(height: 10),
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: selected
                            ? colors.primary
                            : colors.surfaceContainerHighest,
                        child: Icon(
                          selected ? Icons.check : Icons.close,
                          size: 16,
                          color: selected
                              ? colors.onPrimary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Completion history
          Text(
            'Completion History',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            elevation: 0,
            color: colors.surfaceContainerLow,
            child: completions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No completions yet.')),
                  )
                : Column(
                    children: [
                      for (final completion in completions.take(5))
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: colors.primaryContainer,
                            child: Icon(Icons.check, color: colors.primary),
                          ),
                          title: Text(_formatDate(completion.completedAt)),
                          subtitle:
                              completion.note == null ||
                                  completion.note!.isEmpty
                              ? null
                              : Text(completion.note!),
                        ),
                    ],
                  ),
          ),

          const SizedBox(height: 28),

          // Edit button
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditHabitScreen(habit: habit),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Habit'),
            ),
          ),

          const SizedBox(height: 12),

          // Delete button
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () => _deleteHabit(context),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete Habit'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.error),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _statCard(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            Icon(icon, color: colors.primary, size: 28),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    );
  }
}
