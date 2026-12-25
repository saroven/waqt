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
    final String channelId;
    final String channelName;
    final bool playSound;
    final String? rawName;
    final String? iosSound;
    final Importance importance;
    final Priority priority;

    switch (soundMode) {
      case NotificationSoundMode.silent:
        channelId = 'waqt_prayers_silent_v2';
        channelName = 'Prayer Reminders (Silent)';
        playSound = false;
        rawName = null;
        iosSound = null;
        importance = Importance.defaultImportance;
        priority = Priority.defaultPriority;
      case NotificationSoundMode.system:
        channelId = 'waqt_prayers_sys_v2';
        channelName = 'Prayer Reminders (System)';
        playSound = true;
        rawName = null;
        iosSound = null;
        importance = Importance.high;
        priority = Priority.high;
      case NotificationSoundMode.azanChime:
        channelId = 'waqt_prayers_chime_v3';
        channelName = 'Prayer Reminders (Takbir)';
        playSound = true;
        rawName = 'azan_chime';
        iosSound = 'azan_chime.wav';
        importance = Importance.high;
        priority = Priority.high;
      case NotificationSoundMode.shortAzan:
        channelId = 'waqt_prayers_short_v3';
        channelName = 'Prayer Reminders (Short Azan)';
        playSound = true;
        rawName = 'short_azan';
        iosSound = 'short_azan.wav';
        importance = Importance.high;
        priority = Priority.high;
    }

    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription:
            'Exact prayer start, Jam\'at & Sehri/Iftar notifications',
        importance: importance,
        priority: priority,
        playSound: playSound,
        sound: rawName != null
            ? RawResourceAndroidNotificationSound(rawName)
            : null,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: playSound,
        sound: iosSound,
      ),
    );
  }

  static const int ongoingNotificationId = 8888;

  Future<void> showOngoingWaqt({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    try {
      await initialize();
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'waqt_ongoing_v1',
          'Current Waqt Status',
          channelDescription:
              'Persistent status bar notification showing current Waqt & next prayer',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          playSound: false,
          showWhen: false,
          visibility: NotificationVisibility.public,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: false,
          presentBadge: false,
          presentSound: false,
        ),
      );
      await _plugin.show(
        id: ongoingNotificationId,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Waqt ongoing notification error: $e');
    }
  }

  Future<void> cancelOngoingWaqt() async {
    if (kIsWeb) return;
    try {
      await initialize();
      await _plugin.cancel(id: ongoingNotificationId);
    } catch (_) {}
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
    Map<PrayerType, NotificationSoundMode>? prayerSounds,
    required int preJamatMinutes,
    required bool sehriIftarAlerts,
  }) async {
    if (kIsWeb) return 0;
    try {
      await initialize();
      // Keep the ongoing Waqt notification intact while rescheduling prayer alerts.
      final pending = await _plugin.pendingNotificationRequests();
      for (final req in pending) {
        if (req.id != ongoingNotificationId) {
          await _plugin.cancel(id: req.id);
        }
      }

      final strings = AppStrings.of(language);
      final targetTz = tz.getLocation(location.tz);
      final offset = Duration(minutes: (location.offsetHours * 60).round());
      final nowUtc = DateTime.now().toUtc();
      final locNow = nowUtc.add(offset);

      final exactAllowed = await canScheduleExactAlarms();
      var scheduleMode = exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      Future<void> scheduleOne({
        required int id,
        required String title,
        required String body,
        required DateTime utcTime,
        required NotificationSoundMode mode,
      }) async {
        final tzTime = tz.TZDateTime.from(utcTime, targetTz);
        final details = _buildDetails(mode);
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
          scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
          await _plugin.zonedSchedule(
            id: id,
            title: title,
            body: body,
            scheduledDate: tzTime,
            notificationDetails: _buildDetails(NotificationSoundMode.system),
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
          final pSound = prayerSounds?[prayer.type] ?? soundMode;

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
              mode: pSound,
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
                mode: pSound == NotificationSoundMode.silent
                    ? NotificationSoundMode.silent
                    : NotificationSoundMode.system,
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
              mode: soundMode,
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
              mode: soundMode,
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
