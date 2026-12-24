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

class PrayerItem {
  final PrayerType type;
  final DateTime startTime;
  final DateTime? jamatTime;
  final bool isCurrent;
  final bool isNext;
  final bool reminderEnabled;

  const PrayerItem({
    required this.type,
    required this.startTime,
    required this.jamatTime,
    required this.isCurrent,
    required this.isNext,
    required this.reminderEnabled,
  });
}

class DailyPrayerSchedule {
  final DateTime date;
  final List<PrayerItem> prayers;
  final DateTime sunrise;
  final DateTime duhaStart;
  final DateTime tahajjudTime;
  final DateTime sehriEnds;
  final DateTime iftar;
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
    required this.tahajjudTime,
    required this.sehriEnds,
    required this.iftar,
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
