import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/models/habit_completion.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/services/achievement_service.dart';

void main() {
  HabitModel createHabit({
    required Set<int> plannedDays,
    required List<DateTime> completedDates,
  }) {
    return HabitModel(
      id: 'habit-1',
      title: 'Exercise',
      description: '',
      categoryId: 'category-1',
      createdAt: DateTime(2026, 1, 1),
      plannedDays: plannedDays,
      isActive: true,
      completions: completedDates
          .map((date) => HabitCompletion(completedAt: date))
          .toList(),
      achievements: [],
    );
  }

  test('3 consecutive planned days unlock On Fire', () {
    final habit = createHabit(
      plannedDays: {1, 2, 3},
      completedDates: [
        DateTime(2026, 1, 5),
        DateTime(2026, 1, 6),
        DateTime(2026, 1, 7),
      ],
    );

    AchievementServiceImpl().evaluateAchievements(habit);

    expect(habit.achievements.map((achievement) => achievement.id), contains('on_fire'));
  });

  test('7 consecutive planned days unlock Week Warrior', () {
    final habit = createHabit(
      plannedDays: {1, 2, 3, 4, 5, 6, 7},
      completedDates: List.generate(
        7,
        (index) => DateTime(2026, 1, index + 5),
      ),
    );

    AchievementServiceImpl().evaluateAchievements(habit);

    expect(
      habit.achievements.map((achievement) => achievement.id),
      containsAll(['on_fire', 'week_warrior']),
    );
  });

  test('missed planned day breaks the streak', () {
    final habit = createHabit(
      plannedDays: {1, 2, 3},
      completedDates: [
        DateTime(2026, 1, 5),
        DateTime(2026, 1, 7),
      ],
    );

    AchievementServiceImpl().evaluateAchievements(habit);

    expect(habit.achievements, isEmpty);
  });

  test('unplanned weekday does not break the streak', () {
    final habit = createHabit(
      plannedDays: {1, 3, 5},
      completedDates: [
        DateTime(2026, 1, 5),
        DateTime(2026, 1, 6),
        DateTime(2026, 1, 7),
        DateTime(2026, 1, 8),
        DateTime(2026, 1, 9),
      ],
    );

    AchievementServiceImpl().evaluateAchievements(habit);

    expect(habit.achievements.map((achievement) => achievement.id), contains('on_fire'));
  });

  test('global streak uses the best active habit streak', () {
    final exercise = createHabit(
      plannedDays: {1, 2, 3, 4, 5, 6, 7},
      completedDates: [
        DateTime.now().subtract(const Duration(days: 2)),
        DateTime.now().subtract(const Duration(days: 1)),
        DateTime.now(),
      ],
    );
    final reading = createHabit(
      plannedDays: {1},
      completedDates: const [],
    );

    final streak =
        AchievementServiceImpl().calculateGlobalCurrentStreak([exercise, reading]);

    expect(streak, 3);
  });
}