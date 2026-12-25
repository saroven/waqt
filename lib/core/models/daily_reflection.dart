class DailyAyah {
  final String id;
  final String surahEn;
  final String surahBn;
  final String ayahRef;
  final String arabic;
  final String transliteration;
  final String transliterationBn;
  final String meaningEn;
  final String meaningBn;

  const DailyAyah({
    required this.id,
    required this.surahEn,
    required this.surahBn,
    required this.ayahRef,
    required this.arabic,
    required this.transliteration,
    this.transliterationBn = '',
    required this.meaningEn,
    required this.meaningBn,
  });

  factory DailyAyah.fromJson(Map<String, dynamic> json) {
    return DailyAyah(
      id: json['id'] as String,
      surahEn: json['surahEn'] as String,
      surahBn: json['surahBn'] as String,
      ayahRef: json['ayahRef'] as String,
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      transliterationBn: (json['transliterationBn'] as String?) ?? '',
      meaningEn: json['meaningEn'] as String,
      meaningBn: json['meaningBn'] as String,
    );
  }

  String surah(bool isBangla) => isBangla ? surahBn : surahEn;
  String meaning(bool isBangla) => isBangla ? meaningBn : meaningEn;
  String translit(bool isBangla) =>
      isBangla && transliterationBn.isNotEmpty
          ? transliterationBn
          : transliteration;

  static const DailyAyah fallback = DailyAyah(
    id: 'ayah_11',
    surahEn: 'Ar-Ra\'d',
    surahBn: 'আর-রাদ',
    ayahRef: '13:28',
    arabic: 'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
    transliteration: 'Ala bidhikrillahi tatma\'innul-quloob',
    transliterationBn: 'আলা বিজিকরিল্লাহি তাতমাঈন্নুল কুলুব।',
    meaningEn: 'Unquestionably, by the remembrance of Allah hearts are assured.',
    meaningBn: 'জেনে রাখো, আল্লাহর স্মরণেই অন্তরসমূহ প্রশান্তি লাভ করে।',
  );
}

class DailyDhikr {
  final String id;
  final String titleEn;
  final String titleBn;
  final String arabic;
  final String transliteration;
  final String transliterationBn;
  final String meaningEn;
  final String meaningBn;
  final String virtueEn;
  final String virtueBn;
  final String reference;
  final int targetCount;

  const DailyDhikr({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.arabic,
    required this.transliteration,
    this.transliterationBn = '',
    required this.meaningEn,
    required this.meaningBn,
    required this.virtueEn,
    required this.virtueBn,
    required this.reference,
    required this.targetCount,
  });

  factory DailyDhikr.fromJson(Map<String, dynamic> json) {
    return DailyDhikr(
      id: json['id'] as String,
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      transliterationBn: (json['transliterationBn'] as String?) ?? '',
      meaningEn: json['meaningEn'] as String,
      meaningBn: json['meaningBn'] as String,
      virtueEn: json['virtueEn'] as String,
      virtueBn: json['virtueBn'] as String,
      reference: json['reference'] as String,
      targetCount: (json['targetCount'] as num).toInt(),
    );
  }

  String title(bool isBangla) => isBangla ? titleBn : titleEn;
  String meaning(bool isBangla) => isBangla ? meaningBn : meaningEn;
  String virtue(bool isBangla) => isBangla ? virtueBn : virtueEn;
  String translit(bool isBangla) =>
      isBangla && transliterationBn.isNotEmpty
          ? transliterationBn
          : transliteration;

  static const DailyDhikr fallback = DailyDhikr(
    id: 'dhikr_1',
    titleEn: 'SubhanAllahi wa bihamdihi',
    titleBn: 'সুবহানাল্লাহি ওয়া বিহামদিহি',
    arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    transliteration: 'SubhanAllahi wa bihamdihi',
    transliterationBn: 'সুবহানাল্লাহি ওয়া বিহামদিহি।',
    meaningEn: 'Glory be to Allah and praise Him.',
    meaningBn: 'আল্লাহর পবিত্রতা ও তাঁর প্রশংসা জ্ঞাপন করছি।',
    virtueEn:
        'Whoever recites it 100 times a day has their sins forgiven even if like the foam of the sea.',
    virtueBn:
        'প্রতিদিন ১০০ বার পাঠ করলে সমুদ্রের ফেনা সমান গুনাহও ক্ষমা করে দেওয়া হয়।',
    reference: 'Sahih al-Bukhari 6405',
    targetCount: 100,
  );
}
