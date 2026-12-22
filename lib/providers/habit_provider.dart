import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/achievement.dart';
import '../models/habit_model.dart';
import '../models/habit_completion.dart';
import '../services/achievement_service.dart';
import '../services/habit_service_impl.dart';
import '../services/reminder_service.dart';
import '../services/storage_service.dart';
import '../services/shared_preferences_storage_service.dart';

class HabitProvider extends ChangeNotifier {
  final HabitServiceImpl _habitService;
  final StorageService _storageService;
  final AchievementService _achievementService;

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  HabitProvider({
    HabitServiceImpl? habitService,
    StorageService? storageService,
    AchievementService? achievementService,
  }) : _habitService = habitService ?? HabitServiceImpl(),
       _storageService = storageService ?? SharedPreferencesStorageService(),
       _achievementService = achievementService ?? AchievementServiceImpl();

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

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final savedHabits = await _storageService.loadHabits();

      _habitService.restoreHabits(savedHabits);

      for (final habit in savedHabits) {
        _achievementService.evaluateAchievements(habit);
      }

      _isInitialized = true;
      notifyListeners();
    } catch (error) {
      debugPrint('Failed to load habits: $error');
      rethrow;
    }
  }

  Future<void> addHabit(HabitModel habit) async {
    _habitService.addHabit(habit);
    _achievementService.evaluateAchievements(habit);
    notifyListeners();

    try {
      await _storageService.saveHabit(habit);
      await _refreshReminder();
    } catch (error) {
      debugPrint('Failed to save new habit: $error');
      rethrow;
    }
  }

  Future<void> updateHabit(HabitModel habit) async {
    _habitService.editHabit(habit);
    _achievementService.evaluateAchievements(habit);
    notifyListeners();

    try {
      await _storageService.saveHabit(habit);
      await _refreshReminder();
    } catch (error) {
      debugPrint('Failed to update habit: $error');
      rethrow;
    }
  }

  Future<void> deleteHabit(String habitId) async {
    _habitService.deleteHabit(habitId);
    notifyListeners();

    try {
      await _storageService.deleteHabit(habitId);
      await _refreshReminder();
    } catch (error) {
      debugPrint('Failed to delete habit: $error');
      rethrow;
    }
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

  Future<List<Achievement>> toggleHabit(String habitId) async {
    final habit = _habitService.getHabit(habitId);

    if (habit == null) return [];

    final now = DateTime.now();

    if (isCompletedOn(habit, now)) {
      _habitService.removeCompletion(habitId, now);
    } else {
      _habitService.markHabitComplete(
        habitId,
        HabitCompletion(completedAt: now),
      );
    }

    final previousAchievementIds = habit.achievements
        .map((achievement) => achievement.id)
        .toSet();

    final updatedAchievements = _achievementService.evaluateAchievements(habit);

    final newlyUnlocked = updatedAchievements.where((achievement) {
      return !previousAchievementIds.contains(achievement.id);
    }).toList();

    notifyListeners();

    try {
      await _storageService.saveHabit(habit);
      await _refreshReminder();

      return newlyUnlocked;
    } catch (error) {
      debugPrint('Failed to save habit completion: $error');
      rethrow;
    }
  }

  Future<void> _refreshReminder() async {
    final preferences = await SharedPreferences.getInstance();

    if (preferences.getBool(ReminderService.enabledKey) != true) {
      return;
    }

    final hour = preferences.getInt(ReminderService.hourKey) ?? 20;
    final minute = preferences.getInt(ReminderService.minuteKey) ?? 0;

    await ReminderService.instance.schedule(hour, minute, habits);
  }

  int calculateCurrentStreak(HabitModel habit) {
    return _habitService.calculateCurrentStreak(habit);
  }

  int calculateGlobalCurrentStreak(List<HabitModel> habits) {
    return _achievementService.calculateGlobalCurrentStreak(habits);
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
