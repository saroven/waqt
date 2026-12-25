import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/daily_hadith.dart';
import '../models/daily_reflection.dart';
import '../models/dua_entry.dart';
import '../models/islamic_content.dart';
import '../models/location_entry.dart';

class AssetRepository {
  List<LocationEntry>? _locationsCache;
  List<DuaEntry>? _duasCache;
  List<DailyAyah>? _ayahsCache;
  List<DailyDhikr>? _dhikrCache;
  List<AsmaEntry>? _asmaCache;
  List<SurahEntry>? _surahsCache;
  List<DailyHadith>? _hadithCache;

  Future<List<LocationEntry>> loadLocations() async {
    if (_locationsCache != null) return _locationsCache!;
    final raw = await rootBundle.loadString('assets/data/locations.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _locationsCache = decoded
        .map((e) => LocationEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _locationsCache!;
  }

  Future<List<DuaEntry>> loadDuas() async {
    if (_duasCache != null) return _duasCache!;
    final raw = await rootBundle.loadString('assets/data/duas.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _duasCache = decoded
        .map((e) => DuaEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _duasCache!;
  }

  Future<List<DailyAyah>> loadDailyAyahs() async {
    if (_ayahsCache != null) return _ayahsCache!;
    final raw = await rootBundle.loadString('assets/data/daily_ayahs.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _ayahsCache = decoded
        .map((e) => DailyAyah.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _ayahsCache!;
  }

  Future<List<DailyDhikr>> loadDailyDhikr() async {
    if (_dhikrCache != null) return _dhikrCache!;
    final raw = await rootBundle.loadString('assets/data/daily_dhikr.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _dhikrCache = decoded
        .map((e) => DailyDhikr.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _dhikrCache!;
  }

  Future<List<AsmaEntry>> loadAsma() async {
    if (_asmaCache != null) return _asmaCache!;
    final raw = await rootBundle.loadString('assets/data/asma_ul_husna.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _asmaCache = decoded
        .map((e) => AsmaEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _asmaCache!;
  }

  Future<List<SurahEntry>> loadSurahs() async {
    if (_surahsCache != null) return _surahsCache!;
    final raw = await rootBundle.loadString('assets/data/surahs.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _surahsCache = decoded
        .map((e) => SurahEntry.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _surahsCache!;
  }

  Future<List<DailyHadith>> loadDailyHadith() async {
    if (_hadithCache != null) return _hadithCache!;
    final raw = await rootBundle.loadString('assets/data/daily_hadith.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    _hadithCache = decoded
        .map((e) => DailyHadith.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _hadithCache!;
  }
}
