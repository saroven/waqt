class DuaEntry {
  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String arabic;
  final String transliteration;
  final String meaningEn;
  final String meaningBn;
  final String reference;
  final int count;

  const DuaEntry({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.arabic,
    required this.transliteration,
    required this.meaningEn,
    required this.meaningBn,
    required this.reference,
    required this.count,
  });

  factory DuaEntry.fromJson(Map<String, dynamic> json) {
    return DuaEntry(
      id: json['id'] as String,
      category: json['category'] as String,
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      meaningEn: json['meaningEn'] as String,
      meaningBn: json['meaningBn'] as String,
      reference: json['reference'] as String,
      count: (json['count'] as num).toInt(),
    );
  }

  String title(bool isBangla) => isBangla ? titleBn : titleEn;
  String meaning(bool isBangla) => isBangla ? meaningBn : meaningEn;
}
