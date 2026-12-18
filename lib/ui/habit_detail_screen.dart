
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

  void _editHabit(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => EditHabitScreen(habit: habit),
      ),
    );
  }

  void _deleteHabit(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(context).colorScheme;

        return AlertDialog(
          icon: Icon(
            Icons.delete_outline_rounded,
            color: colors.error,
            size: 32,
          ),
          title: const Text('Delete habit?'),
          content: Text(
            'Are you sure you want to delete "${habit.title}"? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () {
                habitProvider.deleteHabit(habit.id);
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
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
      appBar: AppBar(
        title: const Text('Habit Details'),
        actions: [
          IconButton(
            tooltip: 'Edit habit',
            onPressed: () => _editHabit(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete habit',
            onPressed: () => _deleteHabit(context),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Habit header
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: colors.surface,
                      child: Icon(
                        _categoryIcon(),
                        size: 30,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      habit.title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        habit.categoryId,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    if (habit.description.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        habit.description,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onPrimaryContainer,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Progress
              _sectionTitle(context, 'Your Progress'),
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

              const SizedBox(height: 28),

              // Weekly schedule
              _sectionTitle(context, 'Weekly Schedule'),
              const SizedBox(height: 12),

              Card(
                elevation: 0,
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final day = index + 1;
                      final selected = habit.plannedDays.contains(day);

                      return Column(
                        children: [
                          Text(
                            weekdays[index],
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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

              const SizedBox(height: 28),

              // Completion history
              _sectionTitle(context, 'Completion History'),
              const SizedBox(height: 12),

              Card(
                elevation: 0,
                color: colors.surfaceContainerLow,
                child: completions.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No completions yet.'),
                        ),
                      )
                    : Column(
                        children: [
                          for (final completion in completions.take(5))
                            ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 4,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: colors.primaryContainer,
                                child: Icon(
                                  Icons.check,
                                  color: colors.primary,
                                ),
                              ),
                              title: Text(
                                _formatDate(completion.completedAt),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: completion.note == null ||
                                      completion.note!.isEmpty
                                  ? null
                                  : Text(completion.note!),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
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
        padding: const EdgeInsets.symmetric(vertical: 22),
        child: Column(
          children: [
            Icon(icon, color: colors.primary, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
