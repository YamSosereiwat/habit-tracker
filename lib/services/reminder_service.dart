import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/habit_model.dart';

class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  static const enabledKey = 'daily_reminder_enabled';
  static const hourKey = 'daily_reminder_hour';
  static const minuteKey = 'daily_reminder_minute';

  static const int _notificationId = 0;

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _timezoneInitialized = false;

  Future<void> _configureTimezone() async {
    if (_timezoneInitialized) return;

    tz.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    _timezoneInitialized = true;

    debugPrint('Device timezone: ${timezoneInfo.identifier}');
  }

  Future<void> _ensureInitialized() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    await _configureTimezone();

    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(settings);

    _initialized = true;

    debugPrint('Notification plugin initialized.');
  }

  Future<void> initialize(List<HabitModel> habits) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    await _ensureInitialized();

    final preferences = await SharedPreferences.getInstance();

    if (preferences.getBool(enabledKey) != true) return;

    if (!await isNotificationEnabled()) {
      debugPrint('Notifications are disabled.');
      return;
    }

    await schedule(
      preferences.getInt(hourKey) ?? 20,
      preferences.getInt(minuteKey) ?? 0,
      habits,
    );
  }

  Future<bool> requestPermissions() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;

    await _ensureInitialized();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android == null) return false;

    final enabled = await android.areNotificationsEnabled() ?? false;

    if (enabled) return true;

    final granted = await android.requestNotificationsPermission();

    return granted ?? false;
  }

  String _createReminderMessage(List<HabitModel> habits) {
    final today = tz.TZDateTime.now(tz.local);

    final plannedToday = habits.where((habit) {
      return habit.isActive && habit.plannedDays.contains(today.weekday);
    }).toList();

    final incompleteHabits = _incompleteToday(plannedToday, today);

    final remaining = incompleteHabits.length;
    final completed = plannedToday.length - remaining;

    if (plannedToday.isEmpty) {
      return 'Check your planned habits and complete them.';
    }

    if (remaining == 0) {
      return "You've completed all your planned habits today. Great job!";
    }

    if (remaining == 1 && completed == 0) {
      return 'You have 1 habit to complete today.';
    }

    if (remaining == 1) {
      return 'You have 1 habit left. Keep going!';
    }

    if (completed > 0) {
      return 'You have $remaining habits left. Keep going!';
    }

    return 'You have $remaining habits to complete today.';
  }

  List<HabitModel> _incompleteToday(
    List<HabitModel> habits,
    tz.TZDateTime today,
  ) {
    return habits.where((habit) {
      return !habit.completions.any((completion) {
        final completed = completion.completedAt;

        return completed.year == today.year &&
            completed.month == today.month &&
            completed.day == today.day;
      });
    }).toList();
  }

  Future<void> schedule(int hour, int minute, List<HabitModel> habits) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      throw ArgumentError('Invalid reminder time.');
    }

    await _ensureInitialized();

    if (!await isNotificationEnabled()) {
      await _notifications.cancel(_notificationId);
      debugPrint('Notification permission is disabled.');
      return;
    }

    await _notifications.cancel(_notificationId);

    final now = tz.TZDateTime.now(tz.local);

    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduled.isAfter(now)) {
      scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }

    final body = _createReminderMessage(habits);

    await _notifications.zonedSchedule(
      _notificationId,
      'Habit reminder',
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'habit_daily_reminder',
          'Daily habit reminders',
          channelDescription: 'Reminds you to complete your planned habits.',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );

    debugPrint('Reminder message: $body');
    debugPrint('Reminder scheduled for: $scheduled');
  }

  Future<void> refreshForNewDay(List<HabitModel> habits) async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    final preferences = await SharedPreferences.getInstance();

    if (preferences.getBool(enabledKey) != true) return;

    await schedule(
      preferences.getInt(hourKey) ?? 20,
      preferences.getInt(minuteKey) ?? 0,
      habits,
    );
  }

  Future<void> cancel() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;

    await _ensureInitialized();
    await _notifications.cancel(_notificationId);

    debugPrint('Daily reminder cancelled.');
  }

  Future<bool> isNotificationEnabled() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;

    await _ensureInitialized();

    final android = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.areNotificationsEnabled() ?? false;
  }
}
