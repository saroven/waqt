class DuaEntry {
  final String id;
  final String category;
  final String titleEn;
  final String titleBn;
  final String arabic;
  final String transliteration;
  final String transliterationBn;
  final String meaningEn;
  final String meaningBn;
  final String reference;
  final int count;
  final String? noteEn;
  final String? noteBn;

  const DuaEntry({
    required this.id,
    required this.category,
    required this.titleEn,
    required this.titleBn,
    required this.arabic,
    required this.transliteration,
    this.transliterationBn = '',
    required this.meaningEn,
    required this.meaningBn,
    required this.reference,
    required this.count,
    this.noteEn,
    this.noteBn,
  });

  factory DuaEntry.fromJson(Map<String, dynamic> json) {
    return DuaEntry(
      id: json['id'] as String,
      category: json['category'] as String,
      titleEn: json['titleEn'] as String,
      titleBn: json['titleBn'] as String,
      arabic: json['arabic'] as String,
      transliteration: json['transliteration'] as String,
      transliterationBn: (json['transliterationBn'] as String?) ?? '',
      meaningEn: json['meaningEn'] as String,
      meaningBn: json['meaningBn'] as String,
      reference: json['reference'] as String,
      count: (json['count'] as num).toInt(),
      noteEn: json['noteEn'] as String?,
      noteBn: json['noteBn'] as String?,
    );
  }

  String title(bool isBangla) => isBangla ? titleBn : titleEn;
  String meaning(bool isBangla) => isBangla ? meaningBn : meaningEn;
  String translit(bool isBangla) =>
      isBangla && transliterationBn.isNotEmpty
          ? transliterationBn
          : transliteration;
  String? note(bool isBangla) {
    final text = isBangla ? noteBn : noteEn;
    if (text == null || text.isEmpty) return null;
    return text;
  }
}
