import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'app.dart';
import 'providers/habit_provider.dart';
import 'services/reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await habitProvider.initialize();
  if (defaultTargetPlatform == TargetPlatform.android) {
    await ReminderService.instance.initialize(habitProvider.habits);
  }

  runApp(const HabitTrackerApp());
}
