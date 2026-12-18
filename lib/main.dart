import 'package:flutter/material.dart';

import 'app.dart';
import 'providers/habit_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await habitProvider.initialize();

  runApp(const HabitTrackerApp());
}
