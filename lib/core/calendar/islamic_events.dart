import 'package:hijri/hijri_calendar.dart';

class IslamicEvent {
  final int month;
  final int day;
  final String en;
  final String bn;

  const IslamicEvent(this.month, this.day, this.en, this.bn);

  String name(bool isBn) => isBn ? bn : en;

  static const List<IslamicEvent> all = [
    IslamicEvent(1, 1, 'Islamic New Year', 'হিজরি নববর্ষ'),
    IslamicEvent(1, 10, 'Day of Ashura', 'আশুরা'),
    IslamicEvent(3, 12, 'Eid-e-Miladunnabi', 'ঈদে মিলাদুন্নবী'),
    IslamicEvent(7, 27, 'Shab-e-Meraj', 'শবে মেরাজ'),
    IslamicEvent(8, 15, 'Shab-e-Barat', 'শবে বরাত'),
    IslamicEvent(9, 1, 'Ramadan begins', 'রমজান শুরু'),
    IslamicEvent(9, 27, 'Laylat al-Qadr (27th night)', 'শবে কদর (২৭তম রাত)'),
    IslamicEvent(10, 1, 'Eid al-Fitr', 'ঈদুল ফিতর'),
    IslamicEvent(12, 9, 'Day of Arafah', 'আরাফার দিন'),
    IslamicEvent(12, 10, 'Eid al-Adha', 'ঈদুল আজহা'),
  ];
}

/// Hijri conversions that honour the user's moon-sighting offset.
class HijriMath {
  final int offsetDays;

  const HijriMath(this.offsetDays);

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  HijriCalendar fromGregorian(DateTime date) =>
      HijriCalendar.fromDate(_day(date).add(Duration(days: offsetDays)));

  DateTime toGregorian(int year, int month, int day) =>
      _day(HijriCalendar().hijriToGregorian(year, month, day))
          .subtract(Duration(days: offsetDays));

  int daysInMonth(int year, int month) =>
      HijriCalendar().getDaysInMonth(year, month);

  /// The next occurrence of every event, soonest first.
  List<({IslamicEvent event, DateTime date, int daysAway, int hijriYear})>
      upcoming(DateTime today) {
    final from = _day(today);
    final year = fromGregorian(from).hYear;
    final list = [
      for (final e in IslamicEvent.all)
        () {
          var y = year;
          var date = toGregorian(y, e.month, e.day);
          if (date.isBefore(from)) {
            y++;
            date = toGregorian(y, e.month, e.day);
          }
          return (
            event: e,
            date: date,
            daysAway: date.difference(from).inDays,
            hijriYear: y,
          );
        }(),
    ];
    return list..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Ayyam al-Bid: voluntary fasts on the 13th–15th. Excludes Ramadan, and
  /// 13 Dhu al-Hijjah, when fasting is not permitted.
  static bool isWhiteDay(int month, int day) =>
      day >= 13 &&
      day <= 15 &&
      month != 9 &&
      !(month == 12 && day == 13);
}
