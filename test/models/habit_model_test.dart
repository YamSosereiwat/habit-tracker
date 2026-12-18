import 'package:flutter_test/flutter_test.dart';

import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/models/habit_completion.dart';
import 'package:habit_tracker/models/achievement.dart';

void main() {
  late HabitModel habit;

  setUp(() {
    habit = HabitModel(
      id: 'habit_1',
      title: 'Exercise',
      description: 'Daily workout',
      categoryId: 'Health',
      createdAt: DateTime(2026, 1, 1),
      plannedDays: {1, 2, 3, 4, 5},
      isActive: true,
      completions: [
        HabitCompletion(
          completedAt: DateTime(2026, 1, 2, 8),
          note: 'Morning workout',
        ),
      ],
      achievements: [],
    );
  });

  // --------------------------------------------------
  // CREATE HABIT
  // --------------------------------------------------

  group('HabitModel Creation', () {
    test('Should create a habit with the correct values', () {
      expect(habit.id, 'habit_1');
      expect(habit.title, 'Exercise');
      expect(habit.description, 'Daily workout');
      expect(habit.categoryId, 'Health');
      expect(habit.createdAt, DateTime(2026, 1, 1));
      expect(habit.plannedDays, {1, 2, 3, 4, 5});
      expect(habit.isActive, true);
      expect(habit.completions.length, 1);
      expect(habit.achievements, isEmpty);
    });

    test('Should allow an empty description', () {
      final emptyDescriptionHabit = HabitModel(
        id: 'habit_2',
        title: 'Reading',
        description: '',
        categoryId: 'Study',
        createdAt: DateTime(2026, 1, 1),
        plannedDays: {1},
        isActive: true,
        completions: [],
        achievements: [],
      );

      expect(emptyDescriptionHabit.description, '');
    });

    test('Should create a habit with an inactive status', () {
      final inactiveHabit = habit.copyWith(isActive: false);

      expect(inactiveHabit.isActive, false);
    });
  });

  // --------------------------------------------------
  // COPY WITH
  // --------------------------------------------------

  group('HabitModel copyWith', () {
    test('Should update the habit title', () {
      final updatedHabit = habit.copyWith(title: 'Morning Exercise');

      expect(updatedHabit.title, 'Morning Exercise');
      expect(updatedHabit.id, habit.id);
      expect(updatedHabit.description, habit.description);
    });

    test('Should update multiple habit fields', () {
      final updatedHabit = habit.copyWith(
        title: 'Reading',
        description: 'Read books every day',
        categoryId: 'Study',
        isActive: false,
      );

      expect(updatedHabit.title, 'Reading');
      expect(updatedHabit.description, 'Read books every day');
      expect(updatedHabit.categoryId, 'Study');
      expect(updatedHabit.isActive, false);
    });

    test('Should preserve original values when no changes are provided', () {
      final copiedHabit = habit.copyWith();

      expect(copiedHabit.id, habit.id);
      expect(copiedHabit.title, habit.title);
      expect(copiedHabit.description, habit.description);
      expect(copiedHabit.plannedDays, habit.plannedDays);
      expect(copiedHabit.isActive, habit.isActive);
    });

    test('Should not change the original habit', () {
      habit.copyWith(title: 'New Title');

      expect(habit.title, 'Exercise');
    });

    test('Should update planned days', () {
      final updatedHabit = habit.copyWith(plannedDays: {1, 3, 5});

      expect(updatedHabit.plannedDays, {1, 3, 5});
      expect(habit.plannedDays, {1, 2, 3, 4, 5});
    });
  });

  // --------------------------------------------------
  // TO MAP
  // --------------------------------------------------

  group('HabitModel toMap', () {
    test('Should convert habit data into a map', () {
      final result = habit.toMap();

      expect(result['id'], 'habit_1');
      expect(result['title'], 'Exercise');
      expect(result['description'], 'Daily workout');
      expect(result['categoryId'], 'Health');
      expect(result['createdAt'], DateTime(2026, 1, 1).toIso8601String());
      expect(result['plannedDays'], [1, 2, 3, 4, 5]);
      expect(result['isActive'], true);
      expect(result['completions'], isA<List>());
      expect(result['achievements'], isA<List>());
    });

    test('Should serialize completion information', () {
      final result = habit.toMap();

      final completions = result['completions'] as List;

      expect(completions.length, 1);
      expect(completions.first['note'], 'Morning workout');
    });

    test('Should serialize an empty completion list', () {
      final emptyHabit = habit.copyWith(completions: []);

      final result = emptyHabit.toMap();

      expect(result['completions'], isEmpty);
    });
  });

  // --------------------------------------------------
  // FROM MAP
  // --------------------------------------------------

  group('HabitModel fromMap', () {
    test('Should restore a habit from a map', () {
      final map = habit.toMap();

      final restoredHabit = HabitModel.fromMap(map);

      expect(restoredHabit.id, habit.id);
      expect(restoredHabit.title, habit.title);
      expect(restoredHabit.description, habit.description);
      expect(restoredHabit.categoryId, habit.categoryId);
      expect(restoredHabit.createdAt, habit.createdAt);
      expect(restoredHabit.plannedDays, habit.plannedDays);
      expect(restoredHabit.isActive, habit.isActive);
    });

    test('Should restore completion information', () {
      final map = habit.toMap();

      final restoredHabit = HabitModel.fromMap(map);

      expect(restoredHabit.completions.length, 1);
      expect(
        restoredHabit.completions.first.completedAt,
        DateTime(2026, 1, 2, 8),
      );
      expect(restoredHabit.completions.first.note, 'Morning workout');
    });

    test('Should restore empty completion and achievement lists', () {
      final emptyHabit = habit.copyWith(completions: [], achievements: []);

      final restoredHabit = HabitModel.fromMap(emptyHabit.toMap());

      expect(restoredHabit.completions, isEmpty);
      expect(restoredHabit.achievements, isEmpty);
    });
  });

  // --------------------------------------------------
  // SERIALIZATION ROUND TRIP
  // --------------------------------------------------

  group('HabitModel Serialization', () {
    test('Should preserve habit data after converting to map and back', () {
      final restoredHabit = HabitModel.fromMap(habit.toMap());

      expect(restoredHabit.id, habit.id);
      expect(restoredHabit.title, habit.title);
      expect(restoredHabit.description, habit.description);
      expect(restoredHabit.categoryId, habit.categoryId);
      expect(restoredHabit.createdAt, habit.createdAt);
      expect(restoredHabit.plannedDays, habit.plannedDays);
      expect(restoredHabit.isActive, habit.isActive);
      expect(restoredHabit.completions.length, 1);
    });
  });
}
