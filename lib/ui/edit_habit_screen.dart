
import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../widgets/habit_form.dart';

class EditHabitScreen extends StatelessWidget {
  final HabitModel habit;

  const EditHabitScreen({
    super.key,
    required this.habit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Habit'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: HabitForm(habit: habit),
        ),
      ),
    );
  }
}
