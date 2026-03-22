import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/reminder_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: android,
      iOS: darwin,
      macOS: darwin,
    );

    try {
      await _plugin.initialize(settings);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      await _plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (error) {
      debugPrint('Notification init failed: $error');
    }
  }

  Future<void> syncReminder(ReminderModel reminder) async {
    await _plugin.cancelAll();
    if (!reminder.notificationsEnabled) {
      return;
    }

    final scheduledTimes = reminder.customTimes.isNotEmpty
        ? reminder.customTimes
        : _buildTimesFromInterval(reminder);

    for (var i = 0; i < scheduledTimes.length; i++) {
      final time = scheduledTimes[i];
      final parts = time.split(':');
      final scheduledDate = _nextInstance(
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      await _plugin.zonedSchedule(
        i,
        'Su içme zamanı',
        'Bir bardak su içmeyi unutma.',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'water_reminders',
            'Water Reminders',
            channelDescription: 'Drink water reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  List<String> _buildTimesFromInterval(ReminderModel reminder) {
    final interval = reminder.reminderIntervalMinutes ?? 120;
    final startParts = reminder.startTime.split(':');
    final endParts = reminder.endTime.split(':');
    final startMinutes =
        int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

    final times = <String>[];
    for (
      var current = startMinutes;
      current <= endMinutes;
      current += interval
    ) {
      final hour = (current ~/ 60).toString().padLeft(2, '0');
      final minute = (current % 60).toString().padLeft(2, '0');
      times.add('$hour:$minute');
    }
    return times;
  }

  tz.TZDateTime _nextInstance(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
