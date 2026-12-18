import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit_model.dart';
import 'storage_service.dart';

class SharedPreferencesStorageService implements StorageService {
  static const String _storageKey = 'saved_habits';

  Future<void> _pendingWrites = Future<void>.value();

  Future<void> _queueWrite(Future<void> Function() action) {
    final operation = _pendingWrites.then((_) => action());

    // Keep the queue available even if one operation fails.
    _pendingWrites = operation.catchError((Object error) {
      // The original operation still reports its error to its caller.
    });

    return operation;
  }

  @override
  Future<void> saveHabit(HabitModel habit) {
    return _queueWrite(() async {
      final prefs = await SharedPreferences.getInstance();
      final habits = await loadHabits();

      final index = habits.indexWhere((item) => item.id == habit.id);

      if (index == -1) {
        habits.add(habit);
      } else {
        habits[index] = habit;
      }

      final encodedData = jsonEncode(
        habits.map((item) => item.toMap()).toList(),
      );

      final saved = await prefs.setString(_storageKey, encodedData);

      if (!saved) {
        throw Exception('Failed to save habits');
      }
    });
  }

  @override
  Future<List<HabitModel>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(_storageKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    final List<dynamic> decodedData = jsonDecode(savedData);

    return decodedData.map((item) {
      return HabitModel.fromMap(Map<String, dynamic>.from(item));
    }).toList();
  }

  @override
  Future<void> deleteHabit(String habitId) {
    return _queueWrite(() async {
      final prefs = await SharedPreferences.getInstance();
      final habits = await loadHabits();

      habits.removeWhere((habit) => habit.id == habitId);

      final encodedData = jsonEncode(
        habits.map((item) => item.toMap()).toList(),
      );

      final saved = await prefs.setString(_storageKey, encodedData);

      if (!saved) {
        throw Exception('Failed to delete habit');
      }
    });
  }
}
