import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';

import '../models/location_entry.dart';
import '../models/prayer_schedule.dart';

class PrayerTimeEngine {
  static const Map<PrayerType, JamatConfig> defaultJamatConfigs = {
    PrayerType.fajr: JamatConfig(mode: JamatMode.offset, offsetMinutes: 20),
    PrayerType.dhuhr: JamatConfig(mode: JamatMode.offset, offsetMinutes: 15),
    PrayerType.asr: JamatConfig(mode: JamatMode.offset, offsetMinutes: 15),
    PrayerType.maghrib: JamatConfig(mode: JamatMode.offset, offsetMinutes: 7),
    PrayerType.isha: JamatConfig(mode: JamatMode.offset, offsetMinutes: 15),
  };

  static const JamatConfig defaultFridayJumuahConfig = JamatConfig(
    mode: JamatMode.fixed,
    fixedHour: 13,
    fixedMinute: 30,
  );

  CalculationParameters buildParams(WaqtCalcMethod method, AsrMadhab madhab) {
    final params = switch (method) {
      WaqtCalcMethod.islamicFoundationBd => CalculationParameters(
          fajrAngle: 18.0,
          ishaAngle: 18.0,
        )..method = CalculationMethod.karachi,
      WaqtCalcMethod.karachi => CalculationMethod.karachi.getParameters(),
      WaqtCalcMethod.mwl => CalculationMethod.muslim_world_league.getParameters(),
      WaqtCalcMethod.isna => CalculationMethod.north_america.getParameters(),
      WaqtCalcMethod.ummAlQura => CalculationMethod.umm_al_qura.getParameters(),
      WaqtCalcMethod.egyptian => CalculationMethod.egyptian.getParameters(),
      WaqtCalcMethod.singapore => CalculationMethod.singapore.getParameters(),
    };

    params.madhab = madhab == AsrMadhab.hanafi ? Madhab.hanafi : Madhab.shafi;
    return params;
  }

  /// Calculates the Qibla direction in degrees clockwise from true North.
  double calculateQiblaBearing(LocationEntry location) {
    final coordinates = Coordinates(location.lat, location.lon);
    return Qibla(coordinates).direction;
  }

  /// Returns the current wall-clock DateTime represented in UTC matching adhan's utcOffset output.
  DateTime locationNow(LocationEntry location, [DateTime? deviceNow]) {
    final baseUtc = (deviceNow ?? DateTime.now()).toUtc();
    final offset = Duration(minutes: (location.offsetHours * 60).round());
    return baseUtc.add(offset);
  }

  DateTime? _resolveJamat({
    required PrayerType type,
    required DateTime startTime,
    required bool isFriday,
    required Map<PrayerType, JamatConfig> jamatConfigs,
    required JamatConfig? fridayJumuahConfig,
  }) {
    if (isFriday && type == PrayerType.dhuhr && fridayJumuahConfig != null) {
      return fridayJumuahConfig.resolve(startTime);
    }
    return jamatConfigs[type]?.resolve(startTime);
  }

  /// Computes a full daily schedule 100% offline using astronomical math.
  DailyPrayerSchedule computeSchedule({
    required LocationEntry location,
    required DateTime now,
    required WaqtCalcMethod method,
    required AsrMadhab madhab,
    required int hijriOffsetDays,
    required Map<PrayerType, JamatConfig> jamatConfigs,
    JamatConfig? fridayJumuahConfig,
    required Map<PrayerType, bool> reminderToggles,
  }) {
    final coordinates = Coordinates(location.lat, location.lon);
    final params = buildParams(method, madhab);
    final utcOffset = Duration(minutes: (location.offsetHours * 60).round());
    final locNow = now.isUtc ? now : locationNow(location, now);
    final dateComponents = DateComponents(locNow.year, locNow.month, locNow.day);

    final times = PrayerTimes(
      coordinates,
      dateComponents,
      params,
      utcOffset: utcOffset,
    );

    final tomorrow = locNow.add(const Duration(days: 1));
    final tomorrowTimes = PrayerTimes(
      coordinates,
      DateComponents(tomorrow.year, tomorrow.month, tomorrow.day),
      params,
      utcOffset: utcOffset,
    );

    final isFriday = locNow.weekday == DateTime.friday;
    final isTomorrowFriday = tomorrow.weekday == DateTime.friday;

    final startMap = <PrayerType, DateTime>{
      PrayerType.fajr: times.fajr,
      PrayerType.dhuhr: times.dhuhr,
      PrayerType.asr: times.asr,
      PrayerType.maghrib: times.maghrib,
      PrayerType.isha: times.isha,
    };

    PrayerType? currentType;
    PrayerType nextType = PrayerType.fajr;
    DateTime nextTime = tomorrowTimes.fajr;
    DateTime? nextJamat;

    final ordered = PrayerType.values;
    for (var i = 0; i < ordered.length; i++) {
      final type = ordered[i];
      final start = startMap[type]!;
      if (locNow.isBefore(start)) {
        nextType = type;
        nextTime = start;
        nextJamat = _resolveJamat(
          type: type,
          startTime: start,
          isFriday: isFriday,
          jamatConfigs: jamatConfigs,
          fridayJumuahConfig: fridayJumuahConfig,
        );
        if (i > 0) {
          currentType = ordered[i - 1];
        }
        break;
      }
      if (i == ordered.length - 1) {
        currentType = PrayerType.isha;
        nextType = PrayerType.fajr;
        nextTime = tomorrowTimes.fajr;
        nextJamat = _resolveJamat(
          type: PrayerType.fajr,
          startTime: tomorrowTimes.fajr,
          isFriday: isTomorrowFriday,
          jamatConfigs: jamatConfigs,
          fridayJumuahConfig: fridayJumuahConfig,
        );
      }
    }

    // Between sunrise and Dhuhr, Fajr has ended.
    if (currentType == PrayerType.fajr && !locNow.isBefore(times.sunrise)) {
      currentType = null;
    }

    final prayers = ordered.map((type) {
      final start = startMap[type]!;
      final jamat = _resolveJamat(
        type: type,
        startTime: start,
        isFriday: isFriday,
        jamatConfigs: jamatConfigs,
        fridayJumuahConfig: fridayJumuahConfig,
      );
      return PrayerItem(
        type: type,
        startTime: start,
        jamatTime: jamat,
        isCurrent: currentType == type,
        isNext: nextType == type && locNow.isBefore(start),
        reminderEnabled: reminderToggles[type] ?? true,
      );
    }).toList(growable: false);

    // Duha starts ~15 minutes after sunrise; Tahajjud is last third of the night.
    final duhaStart = times.sunrise.add(const Duration(minutes: 15));
    final nightDuration = tomorrowTimes.fajr.difference(times.maghrib);
    final tahajjudTime = times.maghrib.add(
      Duration(seconds: (nightDuration.inSeconds * 2) ~/ 3),
    );

    // Makruh (forbidden) prayer windows:
    // 1. Sunrise to +15m, 2. Zawal (~6m before Dhuhr), 3. Sunset (~15m before Maghrib).
    final makruh = MakruhWindow(
      sunriseStart: times.sunrise,
      sunriseEnd: times.sunrise.add(const Duration(minutes: 15)),
      zawalStart: times.dhuhr.subtract(const Duration(minutes: 6)),
      zawalEnd: times.dhuhr,
      sunsetStart: times.maghrib.subtract(const Duration(minutes: 15)),
      sunsetEnd: times.maghrib,
    );

    final hijriSourceDate = locNow.add(Duration(days: hijriOffsetDays));
    final hijri = HijriCalendar.fromDate(hijriSourceDate);

    return DailyPrayerSchedule(
      date: locNow,
      prayers: prayers,
      sunrise: times.sunrise,
      duhaStart: duhaStart,
      tahajjudTime: tahajjudTime,
      sehriEnds: times.fajr,
      iftar: times.maghrib,
      makruh: makruh,
      nextPrayerType: nextType,
      nextPrayerTime: nextTime,
      nextJamatTime: nextJamat,
      currentPrayerType: currentType,
      hijriDay: hijri.hDay,
      hijriMonth: hijri.hMonth,
      hijriYear: hijri.hYear,
      qiblaBearing: Qibla(coordinates).direction,
    );
  }
}
