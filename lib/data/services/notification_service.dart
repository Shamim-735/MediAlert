import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Schedules recurring daily medication reminders, snooze ("Take Later") alerts,
/// and doctor appointment notifications that fire even when the app is closed.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  void Function(String? payload)? onNotificationTapped;

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: (response) {
        onNotificationTapped?.call(response.payload);
      },
    );
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return true;
    final status = await Permission.notification.request();
    final iosGranted = await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true) ??
        true;
    return status.isGranted || iosGranted;
  }

  Future<void> scheduleDailyMedicationReminder({
    required int id,
    required String medicineName,
    required String dosage,
    required String foodInstruction,
    required int hour,
    required int minute,
    required String payload,
  }) async {
    if (kIsWeb) return;
    await initialize();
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

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medialert_med_reminders',
        'Medication Reminders',
        channelDescription: 'Daily scheduled medication alerts',
        importance: Importance.max,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      'Time to take $medicineName',
      '$dosage • $foodInstruction',
      scheduled,
      details,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> scheduleSnoozeReminder({
    required int id,
    required String medicineName,
    required String dosage,
    required Duration delay,
    required String payload,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final scheduled = tz.TZDateTime.now(tz.local).add(delay);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medialert_med_reminders',
        'Medication Reminders',
        channelDescription: 'Snoozed medication alerts',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      id + 50000,
      'Reminder: $medicineName',
      'Snoozed dose ($dosage) is due now.',
      scheduled,
      details,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleAppointmentReminder({
    required int id,
    required String doctorName,
    required String clinic,
    required DateTime appointmentTime,
  }) async {
    if (kIsWeb) return;
    await initialize();
    final reminderTime = appointmentTime.subtract(const Duration(hours: 1));
    if (reminderTime.isBefore(DateTime.now())) return;

    final scheduled = tz.TZDateTime.from(reminderTime, tz.local);
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'medialert_appointments',
        'Doctor Appointments',
        channelDescription: 'Upcoming doctor appointment reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );

    await _plugin.zonedSchedule(
      id,
      'Upcoming Appointment with $doctorName',
      'In 1 hour at $clinic',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancel(int id) async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancel(id);
  }
}
