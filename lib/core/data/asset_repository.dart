import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/dua_entry.dart';
import '../models/location_entry.dart';

class AssetRepository {
  List<LocationEntry>? _locationsCache;
  List<DuaEntry>? _duasCache;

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
}
