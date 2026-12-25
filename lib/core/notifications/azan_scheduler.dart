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

  /// Checks whether OS notification permission is currently granted.
  /// Returns true on unsupported/headless platforms so tests stay quiet.
  Future<bool> checkPermission() async {
    if (kIsWeb) return true;
    try {
      await initialize();
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await android?.areNotificationsEnabled() ?? true;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final opts = await ios?.checkPermissions();
        return opts?.isEnabled ?? true;
      }
      return true;
    } catch (_) {
      return true;
    }
  }

  /// Schedules a rolling 7-day window of prayer, pre-Jam'at, and Sehri/Iftar reminders offline.
  Future<void> rescheduleWeek({
    required PrayerTimeEngine engine,
    required LocationEntry location,
    required WaqtCalcMethod method,
    required AsrMadhab madhab,
    required int hijriOffsetDays,
    required Map<PrayerType, JamatConfig> jamatConfigs,
    required JamatConfig fridayJumuahConfig,
    required Map<PrayerType, bool> reminderToggles,
    required AppLanguage language,
    required NotificationSoundMode soundMode,
    required int preJamatMinutes,
    required bool sehriIftarAlerts,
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

      final bool useChime = soundMode == NotificationSoundMode.azanChime;
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          useChime ? 'waqt_prayers_chime' : 'waqt_prayers_sys',
          useChime ? 'Prayer Reminders (Takbir)' : 'Prayer Reminders (System)',
          channelDescription: 'Exact prayer start, Jam\'at & Sehri/Iftar notifications',
          importance: Importance.high,
          priority: Priority.high,
          sound: useChime
              ? const RawResourceAndroidNotificationSound('azan_chime')
              : null,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: false,
          presentSound: true,
          sound: useChime ? 'azan_chime.wav' : null,
        ),
      );

      var notifId = 100;
      for (var day = 0; day < 7; day++) {
        final dayDate = locNow.add(Duration(days: day));
        final isFriday = dayDate.weekday == DateTime.friday;
        final schedule = engine.computeSchedule(
          location: location,
          now: dayDate,
          method: method,
          madhab: madhab,
          hijriOffsetDays: hijriOffsetDays,
          jamatConfigs: jamatConfigs,
          fridayJumuahConfig: fridayJumuahConfig,
          reminderToggles: reminderToggles,
        );

        for (final prayer in schedule.prayers) {
          if (!prayer.reminderEnabled) continue;
          final pName = strings.prayerName(prayer.type, isFriday: isFriday);

          final startUtc = prayer.startTime.subtract(offset);
          if (startUtc.isAfter(nowUtc)) {
            await _plugin.zonedSchedule(
              id: notifId++,
              title: strings.isBn ? '$pName-এর ওয়াক্ত শুরু' : '$pName Prayer Time',
              body: prayer.jamatTime != null
                  ? '${strings.jamat}: ${strings.formatTime(prayer.jamatTime!)} • ${location.displayName(strings.isBn)}'
                  : location.displayName(strings.isBn),
              scheduledDate: tz.TZDateTime.from(startUtc, targetTz),
              notificationDetails: details,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            );
          }

          if (preJamatMinutes > 0 && prayer.jamatTime != null) {
            final jamatAlertUtc = prayer.jamatTime!
                .subtract(Duration(minutes: preJamatMinutes))
                .subtract(offset);
            if (jamatAlertUtc.isAfter(nowUtc)) {
              await _plugin.zonedSchedule(
                id: notifId++,
                title: strings.isBn
                    ? '$pName জামাত আর ${strings.formatDigits('$preJamatMinutes')} মি. পর'
                    : '$pName Jam\'at in $preJamatMinutes min',
                body:
                    '${strings.jamat}: ${strings.formatTime(prayer.jamatTime!)} • ${location.displayName(strings.isBn)}',
                scheduledDate: tz.TZDateTime.from(jamatAlertUtc, targetTz),
                notificationDetails: details,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              );
            }
          }
        }

        if (sehriIftarAlerts) {
          final sehriAlertUtc = schedule.sehriEnds
              .subtract(const Duration(minutes: 15))
              .subtract(offset);
          if (sehriAlertUtc.isAfter(nowUtc)) {
            await _plugin.zonedSchedule(
              id: notifId++,
              title: strings.isBn ? 'সেহরি শেষ হতে ১৫ মিনিট বাকি' : 'Sehri ends in 15 minutes',
              body:
                  '${strings.sehriEnds}: ${strings.formatTime(schedule.sehriEnds)} • ${location.displayName(strings.isBn)}',
              scheduledDate: tz.TZDateTime.from(sehriAlertUtc, targetTz),
              notificationDetails: details,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            );
          }

          final iftarUtc = schedule.iftar.subtract(offset);
          if (iftarUtc.isAfter(nowUtc)) {
            await _plugin.zonedSchedule(
              id: notifId++,
              title: strings.isBn ? 'ইফতারের সময় হয়েছে' : 'It\'s Iftar Time',
              body:
                  '${strings.iftar}: ${strings.formatTime(schedule.iftar)} • ${location.displayName(strings.isBn)}',
              scheduledDate: tz.TZDateTime.from(iftarUtc, targetTz),
              notificationDetails: details,
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            );
          }
        }
      }
    } catch (_) {
      // Safe no-op in headless widget/unit tests where native plugin isn't bound.
    }
  }
}
