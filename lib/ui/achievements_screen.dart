import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import '../widgets/achievement_card.dart';
import '../widgets/empty_state.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static const _definitions = <Achievement>[
    Achievement(
      id: 'on_fire',
      title: 'On Fire',
      description: 'Complete 3 planned days in a row.',
      requiredStreakDays: 3,
    ),
    Achievement(
      id: 'week_warrior',
      title: 'Week Warrior',
      description: 'Complete 7 planned days in a row.',
      requiredStreakDays: 7,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: habitProvider,
      builder: (context, _) {
        final habits = habitProvider.habits;
        final activeHabits = habits.where((habit) => habit.isActive).toList();
        final streak = habitProvider.calculateGlobalCurrentStreak(activeHabits);
        return Scaffold(
          appBar: AppBar(title: const Text('Achievements')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: habits.isEmpty
                  ? ListView(
                      children: [
                        const EmptyState(
                          icon: Icons.emoji_events_outlined,
                          title: 'Your first award is waiting',
                          message: 'Keep up with your planned habits to unlock achievements and celebrate your progress.',
                        ),
                      ],
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      children: [
                        Text(
                          'Your achievements',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 12),
                        ..._definitions.map(
                          (definition) {
                            final unlocked =
                                streak >= definition.requiredStreakDays;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: AchievementCard(
                                achievement: Achievement(
                                  id: definition.id,
                                  title: definition.title,
                                  description: definition.description,
                                  requiredStreakDays:
                                      definition.requiredStreakDays,
                                  unlockedAt: unlocked ? DateTime.now() : null,
                                ),
                                habitTitle: '',
                                progress: streak,
                                requiredProgress:
                                    definition.requiredStreakDays,
                                showHabitTitle: false,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Achievement? _findAchievement(HabitModel habit, String id) {
    for (final achievement in habit.achievements) {
      if (achievement.id == id) return achievement;
    }
    return null;
  }
}

class _AchievementItem {
  final String habitTitle;
  final Achievement achievement;
  final DateTime? unlockedAt;

  const _AchievementItem({
    required this.habitTitle,
    required this.achievement,
    required this.unlockedAt,
  });
}
