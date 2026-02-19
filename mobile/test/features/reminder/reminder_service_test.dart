import 'package:design_note/features/reminder/reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeReminderScheduler implements ReminderScheduler {
  int? hour;
  int? minute;
  int scheduleCalls = 0;

  @override
  Future<void> scheduleDaily(int hour, int minute) async {
    this.hour = hour;
    this.minute = minute;
    scheduleCalls += 1;
  }
}

void main() {
  test('setReminderTime persists and schedules daily reminder', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final scheduler = _FakeReminderScheduler();
    final service = ReminderService(prefs: prefs, scheduler: scheduler);

    await service.setReminderTime(21, 30);

    expect(prefs.getInt('reminder_hour'), 21);
    expect(prefs.getInt('reminder_minute'), 30);
    expect(scheduler.hour, 21);
    expect(scheduler.minute, 30);
    expect(scheduler.scheduleCalls, 1);
  });

  test('scheduleFromSavedTime schedules when saved config exists', () async {
    SharedPreferences.setMockInitialValues({'reminder_hour': 8, 'reminder_minute': 15});
    final prefs = await SharedPreferences.getInstance();
    final scheduler = _FakeReminderScheduler();
    final service = ReminderService(prefs: prefs, scheduler: scheduler);

    await service.scheduleFromSavedTime();

    expect(scheduler.hour, 8);
    expect(scheduler.minute, 15);
    expect(scheduler.scheduleCalls, 1);
  });
}
