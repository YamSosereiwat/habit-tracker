import '../models/achievement.dart';
import '../models/habit_model.dart';

abstract class AchievementService {
  List<Achievement> evaluateAchievements(HabitModel habit);
  int calculateGlobalCurrentStreak(List<HabitModel> habits);
}

class AchievementServiceImpl implements AchievementService {
  static const List<Achievement> definitions = [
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
  List<Achievement> evaluateAchievements(HabitModel habit) {
    final streak = _calculateLongestPlannedDayStreak(habit);

    for (final definition in definitions) {
      final alreadyUnlocked = habit.achievements.any(
        (achievement) => achievement.id == definition.id,
      );
      if (alreadyUnlocked || streak.length < definition.requiredStreakDays) {
        continue;
      }

      habit.achievements.add(
        Achievement(
          id: definition.id,
          title: definition.title,
          description: definition.description,
          requiredStreakDays: definition.requiredStreakDays,
          unlockedAt: definition.id == 'on_fire'
              ? streak.onFireUnlockedAt
              : streak.weekWarriorUnlockedAt,
        ),
      );
    }

    return List.unmodifiable(habit.achievements);
  }

  @override
  int calculateGlobalCurrentStreak(List<HabitModel> habits) {
    final activeHabits = habits.where((habit) => habit.isActive).toList();
    if (activeHabits.isEmpty) return 0;

    final today = DateTime.now();
    var date = DateTime(today.year, today.month, today.day);
    var streak = 0;

    while (true) {
      final allCompleted = activeHabits.every((habit) {
        if (!habit.plannedDays.contains(date.weekday)) return false;
        return habit.completions.any((completion) {
          final completedAt = completion.completedAt;
          return completedAt.year == date.year &&
              completedAt.month == date.month &&
              completedAt.day == date.day;
        });
      });

      if (!allCompleted) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
    }

    return streak;
  }

  _PlannedDayStreak _calculateLongestPlannedDayStreak(HabitModel habit) {
    if (habit.plannedDays.isEmpty || habit.completions.isEmpty) {
      return const _PlannedDayStreak(length: 0);
    }

    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final start = DateTime(
      habit.createdAt.year,
      habit.createdAt.month,
      habit.createdAt.day,
    );
    if (start.isAfter(today)) {
      return const _PlannedDayStreak(length: 0);
    }

    var end = today;

    var longestLength = 0;
    var currentLength = 0;
    DateTime? onFireUnlockedAt;
    DateTime? weekWarriorUnlockedAt;
    var date = start;

    while (!date.isAfter(end)) {
      final isPlanned = habit.plannedDays.contains(date.weekday);
      final isCompleted = isPlanned && habit.completions.any((completion) {
        final completedAt = completion.completedAt;
        return completedAt.year == date.year &&
            completedAt.month == date.month &&
            completedAt.day == date.day;
      });

      if (isCompleted) {
        currentLength++;
        if (currentLength > longestLength) longestLength = currentLength;
        if (currentLength == 3) onFireUnlockedAt ??= date;
        if (currentLength == 7) weekWarriorUnlockedAt ??= date;
      } else {
        currentLength = 0;
      }

      date = date.add(const Duration(days: 1));
    }

    return _PlannedDayStreak(
      length: longestLength,
      onFireUnlockedAt: onFireUnlockedAt,
      weekWarriorUnlockedAt: weekWarriorUnlockedAt,
    );
  }
}

class _PlannedDayStreak {
  final int length;
  final DateTime? onFireUnlockedAt;
  final DateTime? weekWarriorUnlockedAt;

  const _PlannedDayStreak({
    required this.length,
    this.onFireUnlockedAt,
    this.weekWarriorUnlockedAt,
  });
}
