import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import 'prayer_service.dart';

/// Schedules the prayer alarms as local notifications, on the device itself.
/// No server and no push: the OS fires them even when the app is closed.
class AlarmService {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// iOS keeps at most 64 pending local notifications per app, so we stay
  /// under that (12 days of 5 prayers) and top it up whenever the app opens.
  static const _maxScheduled = 60;

  static const _android = AndroidNotificationDetails(
    'prayer_alarm',
    'Prayer times',
    channelDescription: 'An alarm at each of the five daily prayers',
    importance: Importance.max,
    priority: Priority.max,
    category: AndroidNotificationCategory.alarm,
    audioAttributesUsage: AudioAttributesUsage.alarm,
    visibility: NotificationVisibility.public,
  );

  static const _ios = DarwinNotificationDetails(
    presentAlert: true,
    presentSound: true,
    presentBanner: true,
  );

  Future<void> init() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  Future<bool> isAllowed() async {
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final opts = await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.checkPermissions();
    return opts?.isEnabled ?? false;
  }

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, sound: true) ??
        false;
  }

  /// Replaces every pending alarm with the next [_maxScheduled] prayers.
  Future<void> schedule(PrayerSchedule schedule) async {
    await _plugin.cancelAll();
    final upcoming = schedule.upcoming(_maxScheduled);
    for (var i = 0; i < upcoming.length; i++) {
      final p = upcoming[i];
      final hh = p.time.hour.toString().padLeft(2, '0');
      final mm = p.time.minute.toString().padLeft(2, '0');
      await _plugin.zonedSchedule(
        id: i,
        scheduledDate: p.time,
        title: p.name,
        body: "It's time for ${p.name} · $hh:$mm",
        notificationDetails: const NotificationDetails(
          android: _android,
          iOS: _ios,
        ),
        androidScheduleMode: AndroidScheduleMode.alarmClock,
      );
    }
  }
}
