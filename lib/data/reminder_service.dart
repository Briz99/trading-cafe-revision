import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The daily study reminder, behind an interface so the app logic can be
/// tested without the phone.
abstract interface class ReminderService {
  /// Asks Android for the notification permission. True when granted.
  Future<bool> requestPermission();

  /// Replaces any previous reminder with one every day at [hour]:[minute].
  Future<void> scheduleDaily({required int hour, required int minute});

  Future<void> cancel();
}

/// Local notifications, scheduled on the phone: no server involved.
class LocalNotificationReminderService implements ReminderService {
  new _(this._plugin);

  static const _reminderId = 1;

  final FlutterLocalNotificationsPlugin _plugin;

  /// Loads time zones and initialises the plugin. Call once at start-up.
  static Future<LocalNotificationReminderService> create() async {
    tz_data.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    return LocalNotificationReminderService._(plugin);
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<void> scheduleDaily({required int hour, required int minute}) async {
    await cancel();
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _reminderId,
      title: 'Trading café',
      body: 'C’est l’heure de ta séance de révision.',
      scheduledDate: next,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Rappel quotidien',
          channelDescription: 'Rappel de la séance de révision du jour',
        ),
      ),
      // Inexact: no special alarm permission needed; a few minutes late is
      // fine for a study reminder.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() => _plugin.cancel(id: _reminderId);
}
