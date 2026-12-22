import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'providers/habit_provider.dart';
import 'services/reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await habitProvider.initialize();
  } catch (error, stackTrace) {
    debugPrint('Habit initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  if (defaultTargetPlatform == TargetPlatform.android) {
    try {
      await ReminderService.instance.initialize(habitProvider.habits);
    } catch (error, stackTrace) {
      debugPrint('Notification initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  runApp(const HabitTrackerApp());
}
