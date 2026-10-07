import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

abstract class ReminderScheduler {
  Future<void> scheduleDaily(int hour, int minute);
}

class NoopReminderScheduler implements ReminderScheduler {
  @override
  Future<void> scheduleDaily(int hour, int minute) async {}
}

class LocalReminderScheduler implements ReminderScheduler {

  final FlutterLocalNotificationsPlugin notifications;
  bool _initialized = false;

  LocalReminderScheduler(this.notifications);

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    await notifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _initialized = true;
  }

  @override
  Future<void> scheduleDaily(int hour, int minute) async {
    await _ensureInitialized();

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await notifications.zonedSchedule(
      1001,
      'Design Note Reminder',
      'Time to write your daily journal entry.',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily Reminder',
          channelDescription: 'Daily journal reminder notifications',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}

class ReminderService {
  static const _hourKey = 'reminder_hour';
  static const _minuteKey = 'reminder_minute';

  final SharedPreferences prefs;
  final ReminderScheduler scheduler;

  ReminderService({required this.prefs, required this.scheduler});

  Future<void> setReminderTime(int hour, int minute) async {
    await prefs.setInt(_hourKey, hour);
    await prefs.setInt(_minuteKey, minute);
    await scheduler.scheduleDaily(hour, minute);
  }

  Future<void> scheduleFromSavedTime() async {
    final hour = prefs.getInt(_hourKey);
    final minute = prefs.getInt(_minuteKey);
    if (hour == null || minute == null) return;
    await scheduler.scheduleDaily(hour, minute);
  }

  ({int hour, int minute})? getSavedReminderTime() {
    final hour = prefs.getInt(_hourKey);
    final minute = prefs.getInt(_minuteKey);
    if (hour == null || minute == null) return null;
    return (hour: hour, minute: minute);
  }
}
