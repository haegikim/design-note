import 'package:design_note/features/reminder/reminder_service.dart';
import 'package:flutter/material.dart';

class ReminderSettingsScreen extends StatefulWidget {
  final ReminderService reminderService;

  const ReminderSettingsScreen({super.key, required this.reminderService});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  TimeOfDay? _selectedTime;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final saved = widget.reminderService.getSavedReminderTime();
    if (saved != null) {
      _selectedTime = TimeOfDay(hour: saved.hour, minute: saved.minute);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 21, minute: 0),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _save() async {
    final time = _selectedTime;
    if (time == null) return;
    setState(() => _saving = true);
    try {
      await widget.reminderService.setReminderTime(time.hour, time.minute);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder saved')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _selectedTime == null ? 'No reminder set' : _selectedTime!.format(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Reminder Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Daily reminder time: $label'),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key('pick_reminder_time'),
              onPressed: _pickTime,
              child: const Text('Select Time'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              key: const Key('save_reminder_time'),
              onPressed: _saving ? null : _save,
              child: _saving ? const CircularProgressIndicator() : const Text('Save Reminder'),
            ),
          ],
        ),
      ),
    );
  }
}
