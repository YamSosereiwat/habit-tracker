import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../widgets/empty_state.dart';
import 'habit_list_screen.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  void _openHabitList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const HabitListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: habitProvider,
      builder: (context, _) {
        final allHabits = habitProvider.habits;

        final habits = allHabits.where((habit) => habit.isActive).toList();

        final summary = _summarize(habits);

        final currentStreak = habits
            .map(habitProvider.calculateCurrentStreak)
            .fold<int>(0, (best, value) => value > best ? value : best);

        final bestStreak = habits
            .map(_calculateBestStreak)
            .fold<int>(0, (best, value) => value > best ? value : best);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const Text('Statistics'),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${allHabits.length} Habits',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  if (habits.isEmpty)
                    const EmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Your progress starts here',
                      message: 'Add habits and record completions to see your streaks and completion rate.',
                    )
                  else ...[
                    // Compact statistics cards.
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 82,
                      children: [
                        _StatCard(
                          title: 'Completion Rate',
                          value: '${(summary.rate * 100).round()}%',
                        ),
                        _StatCard(
                          title: 'Total Completed',
                          value: '${summary.completedDays}',
                        ),
                        _StatCard(
                          title: 'Current Streak',
                          value: '$currentStreak Days',
                        ),
                        _StatCard(
                          title: 'Best Streak',
                          value: '$bestStreak Days',
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Summary heading and View All action.
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Habit Completion Summary',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _openHabitList(context),
                          child: const Text('View All'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Habit completion progress.
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            for (
                              var index = 0;
                              index < habits.length;
                              index++
                            ) ...[
                              if (index > 0) const SizedBox(height: 16),
                              _HabitCompletionSummary(habit: habits[index]),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  _ProgressSummary _summarize(List<HabitModel> habits) {
    final today = DateUtils.dateOnly(DateTime.now());

    var plannedDays = 0;
    var completedDays = 0;

    for (final habit in habits) {
      var date = DateUtils.dateOnly(habit.createdAt);

      while (!date.isAfter(today)) {
        if (habit.plannedDays.contains(date.weekday)) {
          plannedDays++;

          if (habitProvider.isCompletedOn(habit, date)) {
            completedDays++;
          }
        }

        date = date.add(const Duration(days: 1));
      }
    }

    return _ProgressSummary(
      plannedDays: plannedDays,
      completedDays: completedDays,
    );
  }

  int _calculateBestStreak(HabitModel habit) {
    final today = DateUtils.dateOnly(DateTime.now());

    var date = DateUtils.dateOnly(habit.createdAt);
    var current = 0;
    var best = 0;

    while (!date.isAfter(today)) {
      final isPlanned = habit.plannedDays.contains(date.weekday);

      final isCompleted = isPlanned && habitProvider.isCompletedOn(habit, date);

      if (isCompleted) {
        current++;

        if (current > best) {
          best = current;
        }
      } else {
        current = 0;
      }

      date = date.add(const Duration(days: 1));
    }

    return best;
  }
}

class _ProgressSummary {
  final int plannedDays;
  final int completedDays;

  const _ProgressSummary({
    required this.plannedDays,
    required this.completedDays,
  });

  double get rate => plannedDays == 0 ? 0 : completedDays / plannedDays;
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;

  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitCompletionSummary extends StatelessWidget {
  final HabitModel habit;

  const _HabitCompletionSummary({required this.habit});

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());

    var date = DateUtils.dateOnly(habit.createdAt);

    var planned = 0;
    var completed = 0;

    while (!date.isAfter(today)) {
      if (habit.plannedDays.contains(date.weekday)) {
        planned++;

        if (habitProvider.isCompletedOn(habit, date)) {
          completed++;
        }
      }

      date = date.add(const Duration(days: 1));
    }

    final rate = planned == 0 ? 0.0 : completed / planned;

    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                habit.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text('${(rate * 100).round()}%'),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: rate,
            minHeight: 7,
            color: colors.primary,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}
