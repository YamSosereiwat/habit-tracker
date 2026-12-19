import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../widgets/empty_state.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const rangeDays = 30;
    return ListenableBuilder(
      listenable: habitProvider,
      builder: (context, _) {
        final habits = habitProvider.habits
            .where((habit) => habit.isActive)
            .toList();
        final summary = _summarize(habits, rangeDays);
        final currentStreak = habits
            .map(habitProvider.calculateCurrentStreak)
            .fold<int>(0, (best, current) => current > best ? current : best);
        final bestStreak = habits
            .map(_calculateBestStreak)
            .fold<int>(0, (best, current) => current > best ? current : best);

        return Scaffold(
          appBar: AppBar(title: const Text('Statistics')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  if (habits.isEmpty)
                    const EmptyState(
                      icon: Icons.insights_outlined,
                      title: 'Your progress starts here',
                      message: 'Add habits and record completions to see your streaks and completion rate.',
                    )
                  else ...[
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Completion Rate',
                            value: '${(summary.rate * 100).round()}%',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Completed',
                            value: '${summary.completedDays}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Current Streak',
                            value: '$currentStreak Days',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            title: 'Best Streak',
                            value: '$bestStreak Days',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Text(
                      'Habit Completion Summary',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            for (var index = 0; index < habits.length; index++) ...[
                              if (index > 0) const SizedBox(height: 14),
                              _HabitCompletionSummary(
                                habit: habits[index],
                                rangeDays: rangeDays,
                              ),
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

  _ProgressSummary _summarize(List<HabitModel> habits, int rangeDays) {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = today.subtract(Duration(days: rangeDays - 1));
    var plannedDays = 0;
    var completedDays = 0;

    for (var offset = 0; offset < rangeDays; offset++) {
      final date = start.add(Duration(days: offset));
      for (final habit in habits) {
        if (!habit.plannedDays.contains(date.weekday)) continue;
        plannedDays++;
        if (habitProvider.isCompletedOn(habit, date)) completedDays++;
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
      final isCompleted =
          isPlanned && habitProvider.isCompletedOn(habit, date);
      if (isCompleted) {
        current++;
        if (current > best) best = current;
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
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
  final int rangeDays;

  const _HabitCompletionSummary({
    required this.habit,
    required this.rangeDays,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = today.subtract(Duration(days: rangeDays - 1));
    var planned = 0;
    var completed = 0;

    for (var date = start; !date.isAfter(today); date = date.add(const Duration(days: 1))) {
      if (!habit.plannedDays.contains(date.weekday)) continue;
      planned++;
      if (habitProvider.isCompletedOn(habit, date)) completed++;
    }

    final rate = planned == 0 ? 0.0 : completed / planned;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(habit.title)),
            Text('${(rate * 100).round()}%'),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 8,
              color: colors.primary,
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}
