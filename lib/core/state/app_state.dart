import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/asset_repository.dart';
import '../l10n/app_strings.dart';
import '../models/dua_entry.dart';
import '../models/location_entry.dart';
import '../models/prayer_schedule.dart';
import '../notifications/azan_scheduler.dart';
import '../prayer/prayer_time_engine.dart';

class AppState extends ChangeNotifier {
  final AssetRepository repository;
  final PrayerTimeEngine engine;

  AppState({
    AssetRepository? repository,
    PrayerTimeEngine? engine,
  })  : repository = repository ?? AssetRepository(),
        engine = engine ?? PrayerTimeEngine();

  SharedPreferences? _prefs;
  Timer? _ticker;

  bool _isReady = false;
  bool get isReady => _isReady;

  List<LocationEntry> _locations = const [LocationEntry.defaultDhaka];
  List<LocationEntry> get locations => _locations;

  List<DuaEntry> _duas = const [];
  List<DuaEntry> get duas => _duas;

  LocationEntry _location = LocationEntry.defaultDhaka;
  LocationEntry get location => _location;

  AppLanguage _language = AppLanguage.en;
  AppLanguage get language => _language;
  AppStrings get s => AppStrings.of(_language);

  AppThemePreference _themePreference = AppThemePreference.system;
  AppThemePreference get themePreference => _themePreference;

  WaqtCalcMethod _calcMethod = WaqtCalcMethod.islamicFoundationBd;
  WaqtCalcMethod get calcMethod => _calcMethod;

  AsrMadhab _madhab = AsrMadhab.hanafi;
  AsrMadhab get madhab => _madhab;

  int _hijriOffsetDays = 0;
  int get hijriOffsetDays => _hijriOffsetDays;

  final Map<PrayerType, int?> _jamatOffsets = {
    for (final entry in PrayerTimeEngine.defaultJamatOffsets.entries)
      entry.key: entry.value,
  };
  Map<PrayerType, int?> get jamatOffsets => Map.unmodifiable(_jamatOffsets);

  final Map<PrayerType, bool> _reminderToggles = {
    for (final p in PrayerType.values) p: true,
  };
  Map<PrayerType, bool> get reminderToggles => Map.unmodifiable(_reminderToggles);

  int _tasbihCount = 0;
  int get tasbihCount => _tasbihCount;

  int _tasbihTarget = 33;
  int get tasbihTarget => _tasbihTarget;

  int _tasbihTotal = 0;
  int get tasbihTotal => _tasbihTotal;

  DateTime _now = DateTime.now();
  late DailyPrayerSchedule _schedule;
  DailyPrayerSchedule get schedule => _schedule;

  Duration get timeToNextPrayer {
    final locNow = engine.locationNow(_location, _now);
    final diff = _schedule.nextPrayerTime.difference(locNow);
    return diff.isNegative ? Duration.zero : diff;
  }

  Duration get timeToCurrentPrayerEnd {
    final locNow = engine.locationNow(_location, _now);
    final endTime = _schedule.currentPrayerType == PrayerType.fajr
        ? _schedule.sunrise
        : _schedule.nextPrayerTime;
    final diff = endTime.difference(locNow);
    return diff.isNegative ? Duration.zero : diff;
  }

  Future<void> init({bool startTicker = true, bool loadAssets = true}) async {
    _recomputeSchedule();

    _prefs = await SharedPreferences.getInstance();
    _loadPrefs();

    if (loadAssets) {
      final results = await Future.wait([
        repository.loadLocations(),
        repository.loadDuas(),
      ]);
      _locations = results[0] as List<LocationEntry>;
      _duas = results[1] as List<DuaEntry>;

      final savedLocId = _prefs?.getString('location_id') ?? 'bd_dhaka';
      _location = _locations.firstWhere(
        (l) => l.id == savedLocId,
        orElse: () => LocationEntry.defaultDhaka,
      );
    }

    _recomputeSchedule();
    _isReady = true;
    notifyListeners();

    if (startTicker) {
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        final prevMinute = _now.minute;
        _now = DateTime.now();
        final locNow = engine.locationNow(_location, _now);
        if (_now.minute != prevMinute || !locNow.isBefore(_schedule.nextPrayerTime)) {
          _recomputeSchedule();
        }
        notifyListeners();
      });
    }
  }

  void _loadPrefs() {
    final p = _prefs;
    if (p == null) return;

    final langCode = p.getString('language');
    if (langCode == 'bn') _language = AppLanguage.bn;

    final themeIdx = p.getInt('theme_pref');
    if (themeIdx != null && themeIdx >= 0 && themeIdx < AppThemePreference.values.length) {
      _themePreference = AppThemePreference.values[themeIdx];
    }

    final methodIdx = p.getInt('calc_method');
    if (methodIdx != null && methodIdx >= 0 && methodIdx < WaqtCalcMethod.values.length) {
      _calcMethod = WaqtCalcMethod.values[methodIdx];
    }

    final madhabIdx = p.getInt('madhab');
    if (madhabIdx != null && madhabIdx >= 0 && madhabIdx < AsrMadhab.values.length) {
      _madhab = AsrMadhab.values[madhabIdx];
    }

    _hijriOffsetDays = (p.getInt('hijri_offset') ?? 0).clamp(-2, 2);

    for (final prayer in PrayerType.values) {
      final keyOff = 'jamat_${prayer.name}';
      if (p.containsKey(keyOff)) {
        final val = p.getInt(keyOff);
        _jamatOffsets[prayer] = (val == null || val < 0) ? null : val;
      }
      final keyRem = 'rem_${prayer.name}';
      if (p.containsKey(keyRem)) {
        _reminderToggles[prayer] = p.getBool(keyRem) ?? true;
      }
    }

    _tasbihCount = p.getInt('tasbih_count') ?? 0;
    _tasbihTarget = p.getInt('tasbih_target') ?? 33;
    _tasbihTotal = p.getInt('tasbih_total') ?? 0;
  }

  void _recomputeSchedule() {
    _now = DateTime.now();
    _schedule = engine.computeSchedule(
      location: _location,
      now: _now,
      method: _calcMethod,
      madhab: _madhab,
      hijriOffsetDays: _hijriOffsetDays,
      jamatOffsetsMinutes: _jamatOffsets,
      reminderToggles: _reminderToggles,
    );
  }

  Future<void> _syncNotifications() async {
    await AzanScheduler.instance.rescheduleWeek(
      engine: engine,
      location: _location,
      method: _calcMethod,
      madhab: _madhab,
      hijriOffsetDays: _hijriOffsetDays,
      jamatOffsetsMinutes: _jamatOffsets,
      reminderToggles: _reminderToggles,
      language: _language,
    );
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    await _prefs?.setString('language', lang.name);
    unawaited(_syncNotifications());
  }

  Future<void> toggleLanguage() =>
      setLanguage(_language == AppLanguage.en ? AppLanguage.bn : AppLanguage.en);

  Future<void> setThemePreference(AppThemePreference pref) async {
    if (_themePreference == pref) return;
    _themePreference = pref;
    notifyListeners();
    await _prefs?.setInt('theme_pref', pref.index);
  }

  Future<void> setLocation(LocationEntry loc) async {
    _location = loc;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setString('location_id', loc.id);
    unawaited(_syncNotifications());
  }

  Future<void> setCalcMethod(WaqtCalcMethod method) async {
    _calcMethod = method;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('calc_method', method.index);
    unawaited(_syncNotifications());
  }

  Future<void> setMadhab(AsrMadhab madhab) async {
    _madhab = madhab;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('madhab', madhab.index);
    unawaited(_syncNotifications());
  }

  Future<void> setHijriOffset(int days) async {
    final clamped = days.clamp(-2, 2);
    _hijriOffsetDays = clamped;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('hijri_offset', clamped);
  }

  Future<void> setJamatOffset(PrayerType type, int? minutes) async {
    _jamatOffsets[type] = minutes;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('jamat_${type.name}', minutes ?? -1);
    unawaited(_syncNotifications());
  }

  Future<void> toggleReminder(PrayerType type) async {
    final next = !(_reminderToggles[type] ?? true);
    _reminderToggles[type] = next;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setBool('rem_${type.name}', next);
    unawaited(_syncNotifications());
  }

  Future<bool> requestNotificationPermissions() async {
    final granted = await AzanScheduler.instance.requestPermissions();
    if (granted) {
      await _syncNotifications();
    }
    return granted;
  }

  Future<bool> incrementTasbih() async {
    _tasbihCount++;
    _tasbihTotal++;
    final completed = _tasbihTarget > 0 && _tasbihCount >= _tasbihTarget;
    notifyListeners();
    await _prefs?.setInt('tasbih_count', _tasbihCount);
    await _prefs?.setInt('tasbih_total', _tasbihTotal);
    return completed;
  }

  Future<void> resetTasbih() async {
    _tasbihCount = 0;
    notifyListeners();
    await _prefs?.setInt('tasbih_count', 0);
  }

  Future<void> setTasbihTarget(int target) async {
    _tasbihTarget = target;
    if (_tasbihTarget > 0 && _tasbihCount >= _tasbihTarget) {
      _tasbihCount = 0;
    }
    notifyListeners();
    await _prefs?.setInt('tasbih_target', target);
    await _prefs?.setInt('tasbih_count', _tasbihCount);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
