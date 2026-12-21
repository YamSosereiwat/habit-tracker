import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';

class HabitCard extends StatelessWidget {
  final HabitModel habit;
  final VoidCallback? onTap;

  const HabitCard({super.key, required this.habit, this.onTap});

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

  Future<void> _toggleHabit(BuildContext context) async {
    try {
      final unlockedAchievements = await habitProvider.toggleHabit(habit.id);

      if (!context.mounted) return;

      for (final achievement in unlockedAchievements) {
        await _showAchievementDialog(context, achievement);

        if (!context.mounted) return;
      }
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update habit: $error')));
    }
  }

  Future<void> _showAchievementDialog(
    BuildContext context,
    Achievement achievement,
  ) {
    final colors = Theme.of(context).colorScheme;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.emoji_events_rounded,
            color: colors.primary,
            size: 56,
          ),
          title: const Text('Congratulations!', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'You unlocked ${achievement.title}!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(achievement.description, textAlign: TextAlign.center),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Continue'),
            ),
          ],
          actionsAlignment: MainAxisAlignment.center,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = habitProvider;
    final completed = provider.isCompletedToday(habit);
    final streak = provider.calculateCurrentStreak(habit);
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: completed
              ? Colors.green.withValues(alpha: .12)
              : colors.primary.withValues(alpha: .12),
          child: Icon(
            completed ? Icons.check : _categoryIcon(),
            color: completed ? Colors.green : colors.primary,
          ),
        ),
        title: Text(
          habit.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          streak > 0
              ? '$streak day streak'
              : (habit.description.isEmpty
                    ? 'Your daily habit'
                    : habit.description),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: completed ? 'Mark as not completed' : 'Mark as completed',
          onPressed: () => _toggleHabit(context),
          icon: Icon(
            completed ? Icons.check_circle : Icons.circle_outlined,
            color: completed ? Colors.green : null,
            size: 28,
          ),
        ),
      ),
    );
  }
}
