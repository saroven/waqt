import '../models/prayer_schedule.dart';

typedef SalahStatusLookup = SalahStatus Function(DateTime date, PrayerType p);

bool isPrayed(SalahStatus s) =>
    s == SalahStatus.offered || s == SalahStatus.jamat;

/// Read-only statistics derived from the Salah log.
class SalahInsights {
  /// Oldest first, ending today. Each entry is the number prayed, 0–5.
  final List<({DateTime date, int prayed, bool logged})> days;
  final int prayed;
  final int jamat;
  final int missed;

  /// Prayers that could have been logged since tracking began in this window.
  final int possible;
  final int currentStreak;
  final int bestStreak;
  final Map<PrayerType, double> rateByPrayer;

  const SalahInsights({
    required this.days,
    required this.prayed,
    required this.jamat,
    required this.missed,
    required this.possible,
    required this.currentStreak,
    required this.bestStreak,
    required this.rateByPrayer,
  });

  double get completionRate => possible == 0 ? 0 : prayed / possible;
  double get jamatRate => prayed == 0 ? 0 : jamat / prayed;
  bool get isEmpty => prayed == 0 && missed == 0;

  factory SalahInsights.compute({
    required DateTime today,
    required SalahStatusLookup statusOf,
    int windowDays = 35,
    int streakLookbackDays = 730,
  }) {
    // UTC dates: subtracting a day never lands on a DST gap.
    final end = DateTime.utc(today.year, today.month, today.day);
    DateTime back(int n) => end.subtract(Duration(days: n));
    int prayedOn(DateTime d) =>
        PrayerType.values.where((p) => isPrayed(statusOf(d, p))).length;

    final days = <({DateTime date, int prayed, bool logged})>[];
    var prayed = 0, jamat = 0, missed = 0, possible = 0;
    final hits = {for (final p in PrayerType.values) p: 0};
    final chances = {for (final p in PrayerType.values) p: 0};
    var tracking = false;

    for (var i = windowDays - 1; i >= 0; i--) {
      final d = back(i);
      final statuses = {for (final p in PrayerType.values) p: statusOf(d, p)};
      final logged = statuses.values.any((s) => s != SalahStatus.none);
      // Days before the first entry are not failures.
      tracking = tracking || logged;
      days.add((
        date: d,
        prayed: statuses.values.where(isPrayed).length,
        logged: logged,
      ));
      if (!tracking) continue;
      for (final e in statuses.entries) {
        // Today's unlogged prayers may simply not be due yet.
        if (i == 0 && e.value == SalahStatus.none) continue;
        possible++;
        chances[e.key] = chances[e.key]! + 1;
        if (isPrayed(e.value)) {
          prayed++;
          hits[e.key] = hits[e.key]! + 1;
        }
        if (e.value == SalahStatus.jamat) jamat++;
        if (e.value == SalahStatus.missed) missed++;
      }
    }

    var current = 0;
    for (var i = prayedOn(end) == 5 ? 0 : 1; i < streakLookbackDays; i++) {
      if (prayedOn(back(i)) != 5) break;
      current++;
    }
    var best = 0, run = 0;
    for (var i = streakLookbackDays - 1; i >= 0; i--) {
      run = prayedOn(back(i)) == 5 ? run + 1 : 0;
      if (run > best) best = run;
    }

    return SalahInsights(
      days: days,
      prayed: prayed,
      jamat: jamat,
      missed: missed,
      possible: possible,
      currentStreak: current,
      bestStreak: best,
      rateByPrayer: {
        for (final p in PrayerType.values)
          p: chances[p] == 0 ? 0 : hits[p]! / chances[p]!,
      },
    );
  }
}
