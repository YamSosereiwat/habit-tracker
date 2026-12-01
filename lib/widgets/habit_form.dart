import 'package:flutter/material.dart';

import '../models/habit_model.dart';
import '../providers/habit_provider.dart';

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

  static const Color backgroundColor = Color(0xFFF9F8FF);
  static const Color primaryColor = Color(0xFF5541CC);
  static const Color borderColor = Color(0xFFD0CDDA);
  static const Color textColor = Color(0xFF191D30);

  static const List<String> categories = [
    'Health',
    'Fitness',
    'Study',
    'Work',
    'Personal',
  ];

  static const Map<String, IconData> availableIcons = {
    'check': Icons.check,
    'water_drop': Icons.water_drop,
    'menu_book': Icons.menu_book,
    'fitness_center': Icons.fitness_center,
    'dark_mode': Icons.dark_mode,
    'music_note': Icons.music_note,
  };

  static const List<String> availableColors = [
    '#6750E8',
    '#FF9800',
    '#20C568',
    '#3980F6',
    '#E83E95',
    '#12B7A8',
  ];

  static const List<String> weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String selectedCategory = 'Personal';
  String selectedIcon = 'check';
  String selectedColor = '#6750E8';

  Set<int> selectedDays = {};

  bool get isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();

    final habit = widget.habit;

    if (habit != null) {
      _titleController.text = habit.title;
      _descriptionController.text = habit.description;

      selectedCategory = habit.categoryId;
      selectedIcon = habit.iconName;
      selectedColor = habit.colorCode;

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

  Color getColor(String hex) {
    final value = hex.replaceFirst('#', '');

    return Color(int.parse('FF$value', radix: 16));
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
    if (!_formKey.currentState!.validate()) {
      return;
    }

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
        iconName: selectedIcon,
        colorCode: selectedColor,
      );

      habitProvider.addHabit(habit);
    } else {
      final updatedHabit = existingHabit.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        categoryId: selectedCategory,
        plannedDays: Set<int>.from(selectedDays),
        iconName: selectedIcon,
        colorCode: selectedColor,
      );

      habitProvider.updateHabit(updatedHabit);
    }

    Navigator.pop(context);
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget fieldLabel(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    IconData? icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(fontSize: 16, color: textColor),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null
                ? null
                : Icon(icon, color: Colors.grey.shade600),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: primaryColor, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildCategorySelector() {
    final displayedCategories = [
      ...categories,
      if (!categories.contains(selectedCategory)) selectedCategory,
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: displayedCategories.map((category) {
        final isSelected = selectedCategory == category;

        return ChoiceChip(
          label: Text(category),
          selected: isSelected,
          showCheckmark: false,
          labelStyle: TextStyle(
            color: isSelected ? primaryColor : const Color(0xFF4B4A55),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          backgroundColor: Colors.white,
          selectedColor: const Color(0xFFF0EDFF),
          side: BorderSide(
            color: isSelected ? primaryColor : borderColor,
            width: isSelected ? 1.5 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          onSelected: (_) {
            setState(() {
              selectedCategory = category;
            });
          },
        );
      }).toList(),
    );
  }

  Widget buildIconSelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: availableIcons.entries.map((entry) {
        final isSelected = selectedIcon == entry.key;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedIcon = entry.key;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF7059E8) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? primaryColor : borderColor,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Icon(
              entry.value,
              size: 29,
              color: isSelected ? Colors.white : const Color(0xFF4B4A55),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildColorSelector() {
    return Wrap(
      spacing: 14,
      runSpacing: 12,
      children: availableColors.map((colorCode) {
        final isSelected = selectedColor == colorCode;

        return GestureDetector(
          onTap: () {
            setState(() {
              selectedColor = colorCode;
            });
          },
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: getColor(colorCode),
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: textColor, width: 2.5)
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 24)
                : null,
          ),
        );
      }).toList(),
    );
  }

  Widget buildWeekdaySelector() {
    return Row(
      children: List.generate(7, (index) {
        final day = index + 1;
        final isSelected = selectedDays.contains(day);

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 6 ? 0 : 7),
            child: AspectRatio(
              aspectRatio: 1,
              child: GestureDetector(
                onTap: () => toggleDay(day),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? primaryColor : borderColor,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    weekdays[index],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : textColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: textColor, size: 28),
            ),
          ),
          const SizedBox(width: 20),
          Text(
            isEditing ? 'Edit Habit' : 'Add Habit',
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeader(),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                sectionTitle('Habit Information'),

                buildTextField(
                  label: 'Habit Name',
                  controller: _titleController,
                  hint: 'Example: Drink Water',
                  icon: Icons.edit,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a habit name.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 22),

                buildTextField(
                  label: 'Description',
                  controller: _descriptionController,
                  hint: 'Describe your habit',
                  maxLines: 4,
                ),

                const SizedBox(height: 36),

                sectionTitle('Category'),
                buildCategorySelector(),

                const SizedBox(height: 38),

                sectionTitle('Icon'),
                buildIconSelector(),

                const SizedBox(height: 38),

                sectionTitle('Color'),
                buildColorSelector(),

                const SizedBox(height: 38),

                sectionTitle('Repeat'),
                buildWeekdaySelector(),

                const SizedBox(height: 38),

                SizedBox(
                  width: double.infinity,
                  height: 66,
                  child: ElevatedButton(
                    onPressed: saveHabit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: Text(
                      isEditing ? 'Update Habit' : 'Save Habit',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
