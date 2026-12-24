import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_strings.dart';
import '../models/location_entry.dart';
import '../models/prayer_schedule.dart';
import '../prayer/prayer_time_engine.dart';

class AzanScheduler {
  AzanScheduler._();
  static final AzanScheduler instance = AzanScheduler._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    await initialize();

    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final notifGranted = await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();
      return notifGranted ?? false;
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return false;
  }

  /// Schedules a rolling 7-day window of prayer & Jam'at reminders offline.
  Future<void> rescheduleWeek({
    required PrayerTimeEngine engine,
    required LocationEntry location,
    required WaqtCalcMethod method,
    required AsrMadhab madhab,
    required int hijriOffsetDays,
    required Map<PrayerType, int?> jamatOffsetsMinutes,
    required Map<PrayerType, bool> reminderToggles,
    required AppLanguage language,
  }) async {
    if (kIsWeb) return;
    try {
      await initialize();
      await _plugin.cancelAllPendingNotifications();

      final strings = AppStrings.of(language);
      final targetTz = tz.getLocation(location.tz);
      final offset = Duration(minutes: (location.offsetHours * 60).round());
      final nowUtc = DateTime.now().toUtc();
      final locNow = nowUtc.add(offset);

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'waqt_prayers',
          'Prayer Reminders',
          channelDescription: 'Exact prayer start and local Jam\'at notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
          presentSound: true,
        ),
      );

      var notifId = 100;
      for (var day = 0; day < 7; day++) {
        final dayDate = locNow.add(Duration(days: day));
        final schedule = engine.computeSchedule(
          location: location,
          now: dayDate,
          method: method,
          madhab: madhab,
          hijriOffsetDays: hijriOffsetDays,
          jamatOffsetsMinutes: jamatOffsetsMinutes,
          reminderToggles: reminderToggles,
        );

        for (final prayer in schedule.prayers) {
          if (!prayer.reminderEnabled) continue;

          // Prayer start time converted to real UTC instant
          final startUtc = prayer.startTime.subtract(offset);
          if (startUtc.isAfter(nowUtc)) {
            final scheduled = tz.TZDateTime.from(startUtc, targetTz);
            final pName = strings.prayerName(prayer.type);
            await _plugin.zonedSchedule(
              id: notifId++,
              title: strings.isBn ? '$pName-এর ওয়াক্ত শুরু' : '$pName Prayer Time',
              body: prayer.jamatTime != null
                  ? '${strings.jamat}: ${strings.formatTime(prayer.jamatTime!)} • ${location.displayName(strings.isBn)}'
                  : location.displayName(strings.isBn),
              scheduledDate: scheduled,
              notificationDetails: details,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            );
          }
        }
      }
    } catch (e) {
      debugPrint('Waqt notification scheduling skipped: $e');
    }
  }
}
