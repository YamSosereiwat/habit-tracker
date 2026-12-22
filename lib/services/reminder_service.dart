import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/habit_model.dart';

class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  static const enabledKey = 'daily_reminder_enabled';
  static const hourKey = 'daily_reminder_hour';
  static const minuteKey = 'daily_reminder_minute';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize(List<HabitModel> habits) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    tz.initializeTimeZones();
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(
      android: androidSettings,
    );
    await _notifications.initialize(settings);

    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(enabledKey) ?? false) {
      await schedule(
        preferences.getInt(hourKey) ?? 20,
        preferences.getInt(minuteKey) ?? 0,
        habits,
      );
    }
  }

  Future<bool> requestPermissions() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<void> schedule(
    int hour,
    int minute,
    List<HabitModel> habits,
  ) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _notifications.cancel(0);
    final incompleteHabits = _incompleteToday(habits);
    final plannedTodayCount = habits.where((habit) {
      return habit.isActive &&
          habit.plannedDays.contains(DateTime.now().weekday);
    }).length;
    final incompleteTitles = incompleteHabits
        .map((habit) => habit.title.trim())
        .where(
          (title) =>
              title.isNotEmpty && title.toLowerCase() != 'null',
        )
        .toList();
    final habitNames = incompleteTitles.isEmpty
        ? ''
        : ': ${incompleteTitles.join(', ')}';
    final remainingCount = incompleteHabits.length;
    final body = plannedTodayCount == 0
        ? 'No habits are planned for today.'
        : incompleteHabits.isEmpty
            ? 'All planned habits for today are completed.'
            : remainingCount == 1
                ? 'You have 1 habit left to complete today$habitNames'
                : 'You have $remainingCount habits left to complete today$habitNames';
    var scheduled = tz.TZDateTime(
      tz.local,
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      hour,
      minute,
    );
    final now = tz.TZDateTime.now(tz.local);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      0,
      'Habit reminder',
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_daily_reminder',
          'Daily habit reminders',
          channelDescription: 'Reminds you to complete planned habits',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  List<HabitModel> _incompleteToday(List<HabitModel> habits) {
    final today = DateTime.now();
    return habits.where((habit) {
      if (!habit.isActive ||
          !habit.plannedDays.contains(today.weekday)) {
        return false;
      }
      return !habit.completions.any((completion) {
        final completed = completion.completedAt;
        return completed.year == today.year &&
            completed.month == today.month &&
            completed.day == today.day;
      });
    }).toList();
  }

  Future<void> cancel() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _notifications.cancel(0);
  }
}
