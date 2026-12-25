/// Standard Revised Bengali Calendar (Bangladesh) converter.
class BanglaDate {
  final int day;
  final int month; // 1..12 (Boishakh..Chaitra)
  final int year;

  const BanglaDate({
    required this.day,
    required this.month,
    required this.year,
  });

  static const List<String> monthsEn = [
    'Boishakh',
    'Joishtho',
    'Asharh',
    'Srabon',
    'Bhadro',
    'Ashwin',
    'Kartik',
    'Agrahayan',
    'Poush',
    'Magh',
    'Falgun',
    'Chaitra',
  ];

  static const List<String> monthsBn = [
    'বৈশাখ',
    'জ্যৈষ্ঠ',
    'আষাঢ়',
    'শ্রাবণ',
    'ভাদ্র',
    'আশ্বিন',
    'কার্তিক',
    'অগ্রহায়ণ',
    'পৌষ',
    'মাঘ',
    'ফাল্গুন',
    'চৈত্র',
  ];

  static bool _isGregorianLeap(int y) =>
      (y % 4 == 0 && y % 100 != 0) || (y % 400 == 0);

  /// Converts a Gregorian date to the Revised Bangla Calendar used in Bangladesh
  /// (Boishakh–Ashwin = 31 days, Kartik–Chaitra = 30 days, Falgun = 30 in leap year).
  factory BanglaDate.fromGregorian(DateTime date) {
    final gYear = date.year;
    final pohelaBoishakh = DateTime.utc(gYear, 4, 14);
    final target = DateTime.utc(date.year, date.month, date.day);

    final bool beforePohela = target.isBefore(pohelaBoishakh);
    final int bYear = beforePohela ? gYear - 594 : gYear - 593;
    final DateTime startOfBanglaYear =
        beforePohela ? DateTime.utc(gYear - 1, 4, 14) : pohelaBoishakh;

    final int leapGregorianYear = startOfBanglaYear.year + 1;
    final bool isLeap = _isGregorianLeap(leapGregorianYear);

    final monthLengths = <int>[
      31, // Boishakh
      31, // Joishtho
      31, // Asharh
      31, // Srabon
      31, // Bhadro
      31, // Ashwin (revised 2019: 31 days)
      30, // Kartik
      30, // Agrahayan
      30, // Poush
      30, // Magh
      isLeap ? 30 : 29, // Falgun
      30, // Chaitra
    ];

    int remaining = target.difference(startOfBanglaYear).inDays;
    int m = 0;
    while (m < 11 && remaining >= monthLengths[m]) {
      remaining -= monthLengths[m];
      m++;
    }

    return BanglaDate(day: remaining + 1, month: m + 1, year: bYear);
  }
}
