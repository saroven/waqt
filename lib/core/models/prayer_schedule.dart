enum PrayerType {
  fajr,
  dhuhr,
  asr,
  maghrib,
  isha,
}

enum WaqtCalcMethod {
  islamicFoundationBd,
  karachi,
  mwl,
  isna,
  ummAlQura,
  egyptian,
  singapore,
}

enum AsrMadhab {
  hanafi,
  shafi,
}

enum AppLanguage {
  en,
  bn,
}

enum AppThemePreference {
  system,
  light,
  amoled,
}

enum JamatMode {
  off,
  offset,
  fixed,
}

enum NotificationSoundMode {
  system,
  azanChime,
  silent,
  shortAzan,
}

enum WidgetThemeMode {
  emerald,
  light,
  dark,
}

enum AccentPalette {
  emerald,
  sapphire,
  amethyst,
  rosewood,
}

enum SalahStatus {
  none,
  offered,
  jamat,
  missed,
}

enum AmlCategory {
  quran,
  hadith,
  durood,
  istighfar,
  zikr,
}

enum MakruhRelation {
  none,
  beforeStart,
  beforeEnd,
  afterEnd,
}

enum JamatValidationError {
  beforeStart,
  afterEnd,
}

class JamatConfig {
  final JamatMode mode;
  final int offsetMinutes;
  final int fixedHour;
  final int fixedMinute;

  const JamatConfig({
    required this.mode,
    this.offsetMinutes = 15,
    this.fixedHour = 13,
    this.fixedMinute = 30,
  });

  DateTime? resolve(DateTime startTime) {
    switch (mode) {
      case JamatMode.off:
        return null;
      case JamatMode.offset:
        return startTime.add(Duration(minutes: offsetMinutes));
      case JamatMode.fixed:
        return DateTime.utc(
          startTime.year,
          startTime.month,
          startTime.day,
          fixedHour,
          fixedMinute,
        );
    }
  }
}

class MakruhWindow {
  final DateTime sunriseStart;
  final DateTime sunriseEnd;
  final DateTime zawalStart;
  final DateTime zawalEnd;
  final DateTime sunsetStart;
  final DateTime sunsetEnd;

  const MakruhWindow({
    required this.sunriseStart,
    required this.sunriseEnd,
    required this.zawalStart,
    required this.zawalEnd,
    required this.sunsetStart,
    required this.sunsetEnd,
  });

  bool isMakruhAt(DateTime t) {
    return (!t.isBefore(sunriseStart) && t.isBefore(sunriseEnd)) ||
        (!t.isBefore(zawalStart) && t.isBefore(zawalEnd)) ||
        (!t.isBefore(sunsetStart) && t.isBefore(sunsetEnd));
  }
}

class PrayerItem {
  final PrayerType type;
  final DateTime startTime;
  final DateTime endTime;
  final DateTime? jamatTime;
  final DateTime? makruhStart;
  final DateTime? makruhEnd;
  final MakruhRelation makruhRelation;
  final DateTime? recommendedEnd; // Used for Isha (Islamic midnight)
  final bool isCurrent;
  final bool isNext;
  final bool reminderEnabled;

  const PrayerItem({
    required this.type,
    required this.startTime,
    required this.endTime,
    required this.jamatTime,
    this.makruhStart,
    this.makruhEnd,
    this.makruhRelation = MakruhRelation.none,
    this.recommendedEnd,
    required this.isCurrent,
    required this.isNext,
    required this.reminderEnabled,
  });

  bool get hasMakruh =>
      makruhRelation != MakruhRelation.none &&
      makruhStart != null &&
      makruhEnd != null;
}

class DailyPrayerSchedule {
  final DateTime date;
  final List<PrayerItem> prayers;
  final DateTime sunrise;
  final DateTime duhaStart;
  final DateTime islamicMidnight;
  final DateTime tahajjudTime;
  final DateTime sehriEnds;
  final DateTime iftar;
  final MakruhWindow makruh;
  final PrayerType nextPrayerType;
  final DateTime nextPrayerTime;
  final DateTime? nextJamatTime;
  final PrayerType? currentPrayerType;
  final int hijriDay;
  final int hijriMonth;
  final int hijriYear;
  final double qiblaBearing;

  const DailyPrayerSchedule({
    required this.date,
    required this.prayers,
    required this.sunrise,
    required this.duhaStart,
    required this.islamicMidnight,
    required this.tahajjudTime,
    required this.sehriEnds,
    required this.iftar,
    required this.makruh,
    required this.nextPrayerType,
    required this.nextPrayerTime,
    required this.nextJamatTime,
    required this.currentPrayerType,
    required this.hijriDay,
    required this.hijriMonth,
    required this.hijriYear,
    required this.qiblaBearing,
  });
}
