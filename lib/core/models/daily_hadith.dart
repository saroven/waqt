class DailyHadith {
  final String id;
  final String titleEn;
  final String titleBn;
  final String arabic;
  final String meaningEn;
  final String meaningBn;
  final String reference;

  const DailyHadith({
    required this.id,
    required this.titleEn,
    required this.titleBn,
    required this.arabic,
    required this.meaningEn,
    required this.meaningBn,
    required this.reference,
  });

  factory DailyHadith.fromJson(Map<String, dynamic> json) {
    return DailyHadith(
      id: json['id'] as String,
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      arabic: json['arabic'] as String,
      meaningEn: json['meaningEn'] as String,
      meaningBn: json['meaningBn'] as String,
      reference: json['reference'] as String,
    );
  }

  String title(bool isBangla) => isBangla ? titleBn : titleEn;
  String meaning(bool isBangla) => isBangla ? meaningBn : meaningEn;

  static const DailyHadith fallback = DailyHadith(
    id: 'hadith_1',
    titleEn: 'Consistency in Small Deeds',
    titleBn: 'অল্প কিন্তু নিয়মিত আমল',
    arabic: 'أَحَبُّ الْأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ',
    meaningEn:
        'The most beloved of deeds to Allah are those that are most consistent, even if they are small.',
    meaningBn:
        'আল্লাহর কাছে সবচেয়ে প্রিয় আমল হলো সেই আমল, যা নিয়মিত করা হয় — যদিও তা পরিমাণে অল্প হয়।',
    reference: 'Sahih al-Bukhari 6464',
  );
}
