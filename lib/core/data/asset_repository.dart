import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/daily_reflection.dart';
import '../models/dua_entry.dart';
import '../models/location_entry.dart';

class AssetRepository {
  List<LocationEntry>? _locationsCache;
  List<DuaEntry>? _duasCache;
  List<DailyAyah>? _ayahsCache;
  List<DailyDhikr>? _dhikrCache;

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
}
