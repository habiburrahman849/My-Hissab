import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as data;
import 'package:timezone/timezone.dart' as tz;

class Reminders {
  final plugin = FlutterLocalNotificationsPlugin();
  Future<bool> schedule() async {
    data.initializeTimeZones();
    final zone = await const MethodChannel('hissab/device')
        .invokeMethod<String>('timezone');
    tz.setLocalLocation(tz.getLocation(zone ?? 'Asia/Karachi'));
    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('ic_reminder'),
      ),
    );
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    if (await android.requestNotificationsPermission() == false) return false;
    final now = tz.TZDateTime.now(tz.local);
    for (final hour in [9, 13, 17, 21]) {
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
      if (!next.isAfter(now))
        next = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, hour);
      // Stable IDs replace the previous schedules after a restart.
      await plugin.zonedSchedule(
        hour,
        'My Hissab',
        'Any income or expenses to record?',
        next,
        const NotificationDetails(
          android: AndroidNotificationDetails('daily', 'Daily reminders'),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
    return true;
  }
}
