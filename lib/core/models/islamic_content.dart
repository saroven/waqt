class AsmaEntry {
  final int number;
  final String arabic;
  final String transliteration;
  final String transliterationBn;
  final String meaningEn;
  final String meaningBn;

  const AsmaEntry({
    required this.number,
    required this.arabic,
    required this.transliteration,
    required this.transliterationBn,
    required this.meaningEn,
    required this.meaningBn,
  });

  factory AsmaEntry.fromJson(Map<String, dynamic> json) {
    return AsmaEntry(
      number: (json['number'] as num).toInt(),
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      transliterationBn: json['transliterationBn'] as String,
      meaningEn: json['meaningEn'] as String,
      meaningBn: json['meaningBn'] as String,
    );
  }

  String name(bool isBangla) => isBangla ? transliterationBn : transliteration;
  String meaning(bool isBangla) => isBangla ? meaningBn : meaningEn;
}

class SurahAyah {
  final int number;
  final String arabic;
  final String english;
  final String bangla;

  const SurahAyah({
    required this.number,
    required this.arabic,
    required this.english,
    required this.bangla,
  });

  factory SurahAyah.fromJson(Map<String, dynamic> json) {
    return SurahAyah(
      number: (json['n'] as num).toInt(),
      arabic: json['ar'] as String,
      english: json['en'] as String,
      bangla: json['bn'] as String,
    );
  }

  String translation(bool isBangla) => isBangla ? bangla : english;
}

class SurahEntry {
  final int number;
  final String nameEn;
  final String nameBn;
  final String badgeEn;
  final String badgeBn;
  final String arabicName;
  final int ayahCount;
  final List<SurahAyah> ayahs;

  const SurahEntry({
    required this.number,
    required this.nameEn,
    required this.nameBn,
    required this.badgeEn,
    required this.badgeBn,
    required this.arabicName,
    required this.ayahCount,
    required this.ayahs,
  });

  factory SurahEntry.fromJson(Map<String, dynamic> json) {
    final list = (json['ayahs'] as List<dynamic>)
        .map((e) => SurahAyah.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return SurahEntry(
      number: (json['number'] as num).toInt(),
      nameEn: json['nameEn'] as String,
      nameBn: json['nameBn'] as String,
      badgeEn: json['badgeEn'] as String,
      badgeBn: json['badgeBn'] as String,
      arabicName: json['arabicName'] as String,
      ayahCount: (json['ayahCount'] as num).toInt(),
      ayahs: list,
    );
  }

  String name(bool isBangla) => isBangla ? nameBn : nameEn;
  String badge(bool isBangla) => isBangla ? badgeBn : badgeEn;
}
