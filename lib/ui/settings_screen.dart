import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../services/reminder_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _reminderEnabled = false;
  bool _isUpdatingReminder = false;

  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadReminder();
  }

  Future<void> _loadReminder() async {
    final preferences = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _reminderEnabled =
          preferences.getBool(ReminderService.enabledKey) ?? false;

      _reminderTime = TimeOfDay(
        hour: preferences.getInt(ReminderService.hourKey) ?? 20,
        minute: preferences.getInt(ReminderService.minuteKey) ?? 0,
      );
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setReminderEnabled(bool enabled) async {
    if (_isUpdatingReminder) return;

    setState(() => _isUpdatingReminder = true);

    try {
      final preferences = await SharedPreferences.getInstance();

      if (enabled) {
        final granted = await ReminderService.instance.requestPermissions();

        if (!granted) {
          _showMessage('Please allow notifications in your Android settings.');
          return;
        }

        await ReminderService.instance.schedule(
          _reminderTime.hour,
          _reminderTime.minute,
          habitProvider.habits,
        );

        await preferences.setInt(ReminderService.hourKey, _reminderTime.hour);

        await preferences.setInt(
          ReminderService.minuteKey,
          _reminderTime.minute,
        );

        await preferences.setBool(ReminderService.enabledKey, true);

        if (mounted) {
          setState(() => _reminderEnabled = true);
        }

        _showMessage('Daily habit reminder enabled.');
      } else {
        await ReminderService.instance.cancel();

        await preferences.setBool(ReminderService.enabledKey, false);

        if (mounted) {
          setState(() => _reminderEnabled = false);
        }

        _showMessage('Daily habit reminder disabled.');
      }
    } catch (error) {
      debugPrint('Failed to update reminder: $error');
      _showMessage('Could not update reminder. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isUpdatingReminder = false);
      }
    }
  }

  Future<void> _pickReminderTime() async {
    if (!_reminderEnabled || _isUpdatingReminder) return;

    final selected = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (selected == null || !mounted) return;

    setState(() => _isUpdatingReminder = true);

    try {
      final preferences = await SharedPreferences.getInstance();

      await ReminderService.instance.schedule(
        selected.hour,
        selected.minute,
        habitProvider.habits,
      );

      await preferences.setInt(ReminderService.hourKey, selected.hour);

      await preferences.setInt(ReminderService.minuteKey, selected.minute);

      if (mounted) {
        setState(() => _reminderTime = selected);
      }

      _showMessage('Reminder time updated.');
    } catch (error) {
      debugPrint('Failed to change reminder time: $error');
      _showMessage('Could not update reminder time.');
    } finally {
      if (mounted) {
        setState(() => _isUpdatingReminder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              Text(
                'Make your space feel right for you.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),

              // Appearance settings
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined, color: colors.primary),
                          const SizedBox(width: 10),
                          Text(
                            'Appearance',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Choose how Habit Tracker looks on this device.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      ListenableBuilder(
                        listenable: themeProvider,
                        builder: (context, _) {
                          return SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: Icon(Icons.settings_suggest_outlined),
                                label: Text('System'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode_outlined),
                                label: Text('Light'),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode_outlined),
                                label: Text('Dark'),
                              ),
                            ],
                            selected: {themeProvider.themeMode},
                            onSelectionChanged: (selection) {
                              themeProvider.setThemeMode(selection.first);
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Reminder settings
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Daily habit reminder'),
                      subtitle: const Text(
                        'Remind you to complete planned habits.',
                      ),
                      value: _reminderEnabled,
                      onChanged: _isUpdatingReminder
                          ? null
                          : _setReminderEnabled,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: const Text('Reminder time'),
                      subtitle: Text(_reminderTime.format(context)),
                      trailing: _isUpdatingReminder
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.chevron_right),
                      enabled: _reminderEnabled && !_isUpdatingReminder,
                      onTap: _pickReminderTime,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(Icons.spa_outlined, color: colors.primary),
                  ),
                  title: const Text(
                    'Habit Tracker',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Build better days, one habit at a time.',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
