import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../widgets/habit_form.dart';

class EditHabitScreen extends StatelessWidget {
  final HabitModel habit;

  const EditHabitScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8FF),
      body: SafeArea(
        child: SingleChildScrollView(child: HabitForm(habit: habit)),
      ),
    );
  }
}
