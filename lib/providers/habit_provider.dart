import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../models/habit_completion.dart';
import '../services/habit_service_impl.dart';

class HabitProvider extends ChangeNotifier {
  final HabitServiceImpl _habitService;

  HabitProvider({HabitServiceImpl? habitService})
    : _habitService = habitService ?? HabitServiceImpl();

  List<HabitModel> get habits {
    return _habitService.findHabit('');
  }

  List<HabitModel> get todaysHabits {
    final weekday = DateTime.now().weekday;

    return habits.where((habit) {
      return habit.isActive && habit.plannedDays.contains(weekday);
    }).toList();
  }

  int get completedToday {
    return todaysHabits.where(isCompletedToday).length;
  }

  void addHabit(HabitModel habit) {
    _habitService.addHabit(habit);
    notifyListeners();
  }

  void updateHabit(HabitModel habit) {
    _habitService.editHabit(habit);
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habitService.deleteHabit(habitId);
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }

  bool isCompletedToday(HabitModel habit) {
    return isCompletedOn(habit, DateTime.now());
  }

  bool isCompletedOn(HabitModel habit, DateTime date) {
    return habit.completions.any((completion) {
      final completed = completion.completedAt;

      return completed.year == date.year &&
          completed.month == date.month &&
          completed.day == date.day;
    });
  }

  void toggleHabit(String habitId) {
    final habit = _habitService.getHabit(habitId);

    if (habit == null) return;

    final now = DateTime.now();

    if (isCompletedOn(habit, now)) {
      _habitService.removeCompletion(habitId, now);
    } else {
      _habitService.markHabitComplete(
        habitId,
        HabitCompletion(completedAt: now),
      );
    }

    notifyListeners();
  }

  int calculateCurrentStreak(HabitModel habit) {
    return _habitService.calculateCurrentStreak(habit);
  }

  double calculateCompletionRate(
    HabitModel habit,
    DateTime startDate,
    DateTime endDate,
  ) {
    return _habitService.calculateCompletionRate(habit, startDate, endDate);
  }
}

final habitProvider = HabitProvider();
