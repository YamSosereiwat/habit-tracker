import 'package:flutter/material.dart';

import '../widgets/habit_form.dart';

class AddHabitScreen extends StatelessWidget {
  const AddHabitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF9F8FF),
      body: SafeArea(child: SingleChildScrollView(child: HabitForm())),
    );
  }
}
