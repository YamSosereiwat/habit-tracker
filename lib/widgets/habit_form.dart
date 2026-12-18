import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../providers/habit_provider.dart';
import 'weekday_selector.dart';

class HabitForm extends StatefulWidget {
  final HabitModel? habit;

  const HabitForm({super.key, this.habit});

  @override
  State<HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends State<HabitForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  static const List<String> categories = [
    'Health',
    'Study',
    'Fitness',
    'Personal',
    'Other',
  ];

  String selectedCategory = 'Personal';
  Set<int> selectedDays = {};

  @override
  void initState() {
    super.initState();

    final habit = widget.habit;

    if (habit != null) {
      _titleController.text = habit.title;
      _descriptionController.text = habit.description;
      selectedCategory = habit.categoryId;
      selectedDays = Set<int>.from(habit.plannedDays);
    } else {
      selectedDays = {1, 2, 3, 4, 5, 6, 7};
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void toggleDay(int day) {
    setState(() {
      if (selectedDays.contains(day)) {
        selectedDays.remove(day);
      } else {
        selectedDays.add(day);
      }
    });
  }

  void saveHabit() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one weekday.')),
      );
      return;
    }

    final existingHabit = widget.habit;

    if (existingHabit == null) {
      final habit = HabitModel(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: selectedCategory,
        createdAt: DateTime.now(),
        plannedDays: Set<int>.from(selectedDays),
        isActive: true,
        completions: [],
        achievements: [],
      );

      habitProvider.addHabit(habit);
    } else {
      final updatedHabit = existingHabit.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: selectedCategory,
        plannedDays: Set<int>.from(selectedDays),
      );

      habitProvider.updateHabit(updatedHabit);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.habit != null;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Habit title',
              hintText: 'Example: Read for 30 minutes',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a habit title.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Describe your habit',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),

          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),


          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: categories.map((category) {
              return DropdownMenuItem(value: category, child: Text(category));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedCategory = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),

          const Text(
            'Repeat on',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          WeekdaySelector(selectedDays: selectedDays, onDayTap: toggleDay),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: saveHabit,
              child: Text(isEditing ? 'Update Habit' : 'Add Habit'),
            ),
          ),
        ],
      ),
    );
  }
}
