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
    try {
      await initialize();

      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final notifGranted = await android?.requestNotificationsPermission();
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
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestExactAlarmPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      await initialize();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestExactAlarmsPermission() ?? false;
    } catch (_) {
      return false;
    }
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

  Future<bool> canScheduleExactAlarms() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      await initialize();
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.canScheduleExactNotifications() ?? true;
    } catch (_) {
      return true;
    }
  }

  NotificationDetails _buildDetails(NotificationSoundMode soundMode) {
    final bool useChime = soundMode == NotificationSoundMode.azanChime;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        useChime ? 'waqt_prayers_chime_v2' : 'waqt_prayers_sys_v2',
        useChime ? 'Prayer Reminders (Takbir)' : 'Prayer Reminders (System)',
        channelDescription:
            'Exact prayer start, Jam\'at & Sehri/Iftar notifications',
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
  }

  Future<int> pendingCount() async {
    if (kIsWeb) return 0;
    try {
      await initialize();
      final list = await _plugin.pendingNotificationRequests();
      return list.length;
    } catch (_) {
      return 0;
    }
  }

  Future<bool> sendTestNotification({
    required AppLanguage language,
    required NotificationSoundMode soundMode,
  }) async {
    if (kIsWeb) return false;
    try {
      await initialize();
      final granted = await checkPermission();
      if (!granted) {
        await requestPermissions();
      }
      final s = AppStrings.of(language);
      final title = s.isBn ? 'ওয়াক্ত টেস্ট নোটিফিকেশন' : 'Waqt Test Notification';
      final body = s.isBn
          ? 'আজান রিমাইন্ডার সঠিকভাবে কাজ করছে।'
          : 'Prayer alerts are working properly.';
      try {
        await _plugin.show(
          id: 9999,
          title: title,
          body: body,
          notificationDetails: _buildDetails(soundMode),
        );
      } catch (_) {
        // Fallback to system sound if raw sound fails for any reason.
        await _plugin.show(
          id: 9999,
          title: title,
          body: body,
          notificationDetails: _buildDetails(NotificationSoundMode.system),
        );
      }
      return true;
    } catch (e) {
      debugPrint('Waqt test notification failed: $e');
      return false;
    }
  }

  /// Schedules a rolling 7-day window of prayer, pre-Jam'at, and Sehri/Iftar reminders offline.
  /// Returns the number of notifications scheduled.
  Future<int> rescheduleWeek({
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
    if (kIsWeb) return 0;
    try {
      await initialize();
      await _plugin.cancelAllPendingNotifications();

      final strings = AppStrings.of(language);
      final targetTz = tz.getLocation(location.tz);
      final offset = Duration(minutes: (location.offsetHours * 60).round());
      final nowUtc = DateTime.now().toUtc();
      final locNow = nowUtc.add(offset);

      final exactAllowed = await canScheduleExactAlarms();
      var scheduleMode = exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      var details = _buildDetails(soundMode);

      Future<void> scheduleOne({
        required int id,
        required String title,
        required String body,
        required DateTime utcTime,
      }) async {
        final tzTime = tz.TZDateTime.from(utcTime, targetTz);
        try {
          await _plugin.zonedSchedule(
            id: id,
            title: title,
            body: body,
            scheduledDate: tzTime,
            notificationDetails: details,
            androidScheduleMode: scheduleMode,
          );
        } catch (_) {
          // Recover automatically from exact-alarm denial or missing raw sound.
          scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
          details = _buildDetails(NotificationSoundMode.system);
          await _plugin.zonedSchedule(
            id: id,
            title: title,
            body: body,
            scheduledDate: tzTime,
            notificationDetails: details,
            androidScheduleMode: scheduleMode,
          );
        }
      }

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
            await scheduleOne(
              id: notifId++,
              title:
                  strings.isBn ? '$pName-এর ওয়াক্ত শুরু' : '$pName Prayer Time',
              body: prayer.jamatTime != null
                  ? '${strings.jamat}: ${strings.formatTime(prayer.jamatTime!)} • ${location.displayName(strings.isBn)}'
                  : location.displayName(strings.isBn),
              utcTime: startUtc,
            );
          }

          if (preJamatMinutes > 0 && prayer.jamatTime != null) {
            final jamatAlertUtc = prayer.jamatTime!
                .subtract(Duration(minutes: preJamatMinutes))
                .subtract(offset);
            if (jamatAlertUtc.isAfter(nowUtc)) {
              await scheduleOne(
                id: notifId++,
                title: strings.isBn
                    ? '$pName জামাত আর ${strings.formatDigits('$preJamatMinutes')} মি. পর'
                    : '$pName Jam\'at in $preJamatMinutes min',
                body:
                    '${strings.jamat}: ${strings.formatTime(prayer.jamatTime!)} • ${location.displayName(strings.isBn)}',
                utcTime: jamatAlertUtc,
              );
            }
          }
        }

        if (sehriIftarAlerts) {
          final sehriAlertUtc = schedule.sehriEnds
              .subtract(const Duration(minutes: 15))
              .subtract(offset);
          if (sehriAlertUtc.isAfter(nowUtc)) {
            await scheduleOne(
              id: notifId++,
              title: strings.isBn
                  ? 'সেহরি শেষ হতে ১৫ মিনিট বাকি'
                  : 'Sehri ends in 15 minutes',
              body:
                  '${strings.sehriEnds}: ${strings.formatTime(schedule.sehriEnds)} • ${location.displayName(strings.isBn)}',
              utcTime: sehriAlertUtc,
            );
          }

          final iftarUtc = schedule.iftar.subtract(offset);
          if (iftarUtc.isAfter(nowUtc)) {
            await scheduleOne(
              id: notifId++,
              title:
                  strings.isBn ? 'ইফতারের সময় হয়েছে' : 'It\'s Iftar Time',
              body:
                  '${strings.iftar}: ${strings.formatTime(schedule.iftar)} • ${location.displayName(strings.isBn)}',
              utcTime: iftarUtc,
            );
          }
        }
      }
      return notifId - 100;
    } catch (e) {
      debugPrint('Waqt notification scheduling error: $e');
      return 0;
    }
  }
}
