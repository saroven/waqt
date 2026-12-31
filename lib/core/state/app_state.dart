import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../calendar/bangla_date.dart';
import '../calendar/islamic_events.dart';
import '../data/asset_repository.dart';
import '../insights/salah_insights.dart';
import '../l10n/app_strings.dart';
import '../models/daily_hadith.dart';
import '../models/daily_reflection.dart';
import '../models/dua_entry.dart';
import '../models/islamic_content.dart';
import '../models/location_entry.dart';
import '../models/prayer_schedule.dart';
import '../notifications/azan_scheduler.dart';
import '../prayer/prayer_time_engine.dart';
import '../zakat/zakat_calculator.dart';
import 'backup_codec.dart';

class AppState extends ChangeNotifier {
  static const MethodChannel _widgetChannel =
      MethodChannel('com.waqt.app/widget');
  static const MethodChannel _locationChannel =
      MethodChannel('com.waqt.app/location');

  final AssetRepository repository;
  final PrayerTimeEngine engine;

  AppState({
    AssetRepository? repository,
    PrayerTimeEngine? engine,
  })  : repository = repository ?? AssetRepository(),
        engine = engine ?? PrayerTimeEngine();

  SharedPreferences? _prefs;
  Timer? _ticker;
  bool _tickerEnabled = false;
  bool _inForeground = true;

  /// Emits once per second while foregrounded so only countdown widgets repaint.
  final ValueNotifier<DateTime> clockTick = ValueNotifier<DateTime>(DateTime.now());

  bool _isReady = false;
  bool get isReady => _isReady;

  bool _hasNotificationPermission = true;
  bool get hasNotificationPermission => _hasNotificationPermission;

  bool _canScheduleExactAlarms = true;
  bool get canScheduleExactAlarms => _canScheduleExactAlarms;

  int _scheduledNotificationsCount = 0;
  int get scheduledNotificationsCount => _scheduledNotificationsCount;

  bool _permissionBannerDismissed = false;
  bool get showNotificationBanner =>
      !_hasNotificationPermission &&
      !_permissionBannerDismissed &&
      _reminderToggles.values.any((enabled) => enabled);

  List<LocationEntry> _locations = const [LocationEntry.defaultDhaka];
  List<LocationEntry> get locations => _locations;

  List<DuaEntry> _duas = const [];
  List<DuaEntry> get duas => _duas;

  List<DailyAyah> _dailyAyahs = const [];
  List<DailyAyah> get dailyAyahs => _dailyAyahs;

  List<DailyDhikr> _dailyDhikr = const [];
  List<DailyDhikr> get dailyDhikr => _dailyDhikr;

  int _ayahOffset = 0;
  int _dhikrOffset = 0;

  int _dayIndex(DateTime date, int length, int offset) {
    final epochDay =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
            Duration.millisecondsPerDay;
    return ((epochDay + offset) % length + length) % length;
  }

  DailyAyah get todayAyah {
    if (_dailyAyahs.isEmpty) return DailyAyah.fallback;
    final idx = _dayIndex(_schedule.date, _dailyAyahs.length, _ayahOffset);
    return _dailyAyahs[idx];
  }

  DailyDhikr get todayDhikr {
    if (_dailyDhikr.isEmpty) return DailyDhikr.fallback;
    final idx = _dayIndex(_schedule.date, _dailyDhikr.length, _dhikrOffset);
    return _dailyDhikr[idx];
  }

  void cycleAyah(int delta) {
    if (_dailyAyahs.length <= 1) return;
    _ayahOffset += delta;
    notifyListeners();
  }

  void cycleDhikr(int delta) {
    if (_dailyDhikr.length <= 1) return;
    _dhikrOffset += delta;
    notifyListeners();
  }

  LocationEntry _location = LocationEntry.defaultDhaka;
  LocationEntry get location => _location;

  AppLanguage _language = AppLanguage.en;
  AppLanguage get language => _language;
  AppStrings get s => AppStrings.of(_language);

  AppThemePreference _themePreference = AppThemePreference.system;
  AppThemePreference get themePreference => _themePreference;

  AccentPalette _accent = AccentPalette.emerald;
  AccentPalette get accent => _accent;

  bool _glassEffects = true;
  bool get glassEffects => _glassEffects;

  WaqtCalcMethod _calcMethod = WaqtCalcMethod.islamicFoundationBd;
  WaqtCalcMethod get calcMethod => _calcMethod;

  AsrMadhab _madhab = AsrMadhab.hanafi;
  AsrMadhab get madhab => _madhab;

  int _hijriOffsetDays = 0;
  int get hijriOffsetDays => _hijriOffsetDays;

  bool _showBanglaDate = true;
  bool get showBanglaDate => _showBanglaDate;

  NotificationSoundMode _soundMode = NotificationSoundMode.azanChime;
  NotificationSoundMode get soundMode => _soundMode;

  int _preJamatMinutes = 10;
  int get preJamatMinutes => _preJamatMinutes;

  bool _sehriIftarAlerts = false;
  bool get sehriIftarAlerts => _sehriIftarAlerts;

  final Map<PrayerType, JamatConfig> _jamatConfigs = {
    for (final entry in PrayerTimeEngine.defaultJamatConfigs.entries)
      entry.key: entry.value,
  };
  Map<PrayerType, JamatConfig> get jamatConfigs =>
      Map.unmodifiable(_jamatConfigs);

  JamatConfig _fridayJumuahConfig = PrayerTimeEngine.defaultFridayJumuahConfig;
  JamatConfig get fridayJumuahConfig => _fridayJumuahConfig;

  final Map<PrayerType, bool> _reminderToggles = {
    for (final p in PrayerType.values) p: true,
  };
  Map<PrayerType, bool> get reminderToggles =>
      Map.unmodifiable(_reminderToggles);

  final Map<PrayerType, NotificationSoundMode> _prayerSounds = {};
  NotificationSoundMode soundModeFor(PrayerType type) =>
      _prayerSounds[type] ?? _soundMode;

  WidgetThemeMode _widgetTheme = WidgetThemeMode.emerald;
  WidgetThemeMode get widgetTheme => _widgetTheme;

  bool _ongoingWaqtNotif = false;
  bool get ongoingWaqtNotif => _ongoingWaqtNotif;

  final Set<String> _fastingDates = {};
  bool isFastingOn(DateTime date) => _fastingDates.contains(_dateKey(date));
  int fastedCountForDates(Iterable<DateTime> dates) =>
      dates.where(isFastingOn).length;

  final Map<String, SalahStatus> _salahLogs = {};
  SalahStatus salahStatus(DateTime date, PrayerType prayer) =>
      _salahLogs['${_dateKey(date)}_${prayer.name}'] ?? SalahStatus.none;

  int get totalPrayedCount => _salahLogs.values.where(isPrayed).length;
  int get totalJamatCount =>
      _salahLogs.values.where((s) => s == SalahStatus.jamat).length;

  SalahInsights salahInsights() => SalahInsights.compute(
        today: _schedule.date,
        statusOf: salahStatus,
      );

  HijriMath get hijriMath => HijriMath(_hijriOffsetDays);

  ZakatInputs _zakatInputs = const ZakatInputs();
  ZakatInputs get zakatInputs => _zakatInputs;

  final Set<String> _ayahBookmarks = {};
  bool isAyahBookmarked(int surah, int ayah) =>
      _ayahBookmarks.contains('$surah:$ayah');

  /// Bookmarked (surah, ayah) pairs in reading order.
  List<({int surah, int ayah})> get ayahBookmarks {
    final list = <({int surah, int ayah})>[];
    for (final key in _ayahBookmarks) {
      final parts = key.split(':').map(int.tryParse).toList();
      if (parts.length == 2 && parts[0] != null && parts[1] != null) {
        list.add((surah: parts[0]!, ayah: parts[1]!));
      }
    }
    return list
      ..sort((a, b) =>
          a.surah != b.surah ? a.surah - b.surah : a.ayah - b.ayah);
  }

  final Map<int, int> _lastReadAyah = {};
  int? lastReadAyah(int surah) => _lastReadAyah[surah];

  final Map<PrayerType, int> _qazaCounts = {
    for (final p in PrayerType.values) p: 0,
  };
  int qazaCount(PrayerType prayer) => _qazaCounts[prayer] ?? 0;
  int get totalQazaCount =>
      _qazaCounts.values.fold(0, (sum, count) => sum + count);

  static String _dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  List<AsmaEntry> _asmaList = const [];
  List<AsmaEntry> get asmaList => _asmaList;

  List<SurahEntry> _surahs = const [];
  List<SurahEntry> get surahs => _surahs;

  final Set<String> _jumuahDoneKeys = {};
  bool isJumuahItemDone(DateTime date, String itemId) =>
      _jumuahDoneKeys.contains('${_dateKey(date)}_$itemId');

  int jumuahDoneCount(DateTime date, List<String> itemIds) =>
      itemIds.where((id) => isJumuahItemDone(date, id)).length;

  int _quranPagesRead = 0;
  int get quranPagesRead => _quranPagesRead;

  int _quranDailyGoal = 5;
  int get quranDailyGoal => _quranDailyGoal;

  int _quranTodayPages = 0;
  String _quranTodayKey = '';
  int get quranTodayPages {
    final todayKey = _dateKey(_schedule.date);
    return _quranTodayKey == todayKey ? _quranTodayPages : 0;
  }

  int get currentQuranJuz => ((_quranPagesRead / 604) * 30).ceil().clamp(1, 30);
  double get quranKhatamProgress => (_quranPagesRead / 604.0).clamp(0.0, 1.0);

  List<DailyHadith> _dailyHadiths = const [];
  List<DailyHadith> get dailyHadiths => _dailyHadiths;

  DailyHadith get todayHadith {
    if (_dailyHadiths.isEmpty) return DailyHadith.fallback;
    final idx = _dayIndex(_schedule.date, _dailyHadiths.length, 0);
    return _dailyHadiths[idx];
  }

  final Map<String, int> _amlCounts = {};
  static const Map<AmlCategory, int> _defaultAmlTargets = {
    AmlCategory.quran: 5,
    AmlCategory.hadith: 1,
    AmlCategory.durood: 100,
    AmlCategory.istighfar: 100,
    AmlCategory.zikr: 33,
  };
  final Map<AmlCategory, int> _amlTargets = {..._defaultAmlTargets};

  int amlTarget(AmlCategory cat) =>
      cat == AmlCategory.quran ? _quranDailyGoal : (_amlTargets[cat] ?? 1);

  int amlCount(DateTime date, AmlCategory cat) {
    if (cat == AmlCategory.quran) {
      final key = _dateKey(date);
      return _quranTodayKey == key ? _quranTodayPages : 0;
    }
    return _amlCounts['${_dateKey(date)}_${cat.name}'] ?? 0;
  }

  bool isAmlDone(DateTime date, AmlCategory cat) =>
      amlCount(date, cat) >= amlTarget(cat);

  int amlDoneCount(DateTime date) =>
      AmlCategory.values.where((c) => isAmlDone(date, c)).length;

  AmlCategory? nextIncompleteAml(DateTime date) {
    for (final c in AmlCategory.values) {
      if (!isAmlDone(date, c)) return c;
    }
    return null;
  }

  List<({DateTime date, int done})> weeklyAmlCounts(DateTime today) {
    return List.generate(7, (idx) {
      final d = today.subtract(Duration(days: 6 - idx));
      return (date: d, done: amlDoneCount(d));
    }, growable: false);
  }

  int amlStreak(DateTime today) {
    var streak = 0;
    var check = today;
    // Allow today to still be in progress if yesterday was active.
    if (amlDoneCount(check) == 0) {
      check = check.subtract(const Duration(days: 1));
    }
    for (var i = 0; i < 60; i++) {
      if (amlDoneCount(check) > 0) {
        streak++;
        check = check.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  final Set<String> _favoriteDuaIds = {};
  Set<String> get favoriteDuaIds => Set.unmodifiable(_favoriteDuaIds);

  double _duaArabicSize = 22.0;
  double get duaArabicSize => _duaArabicSize;

  int _tasbihCount = 0;
  int get tasbihCount => _tasbihCount;

  int _tasbihTarget = 33;
  int get tasbihTarget => _tasbihTarget;

  int _tasbihTotal = 0;
  int get tasbihTotal => _tasbihTotal;

  DateTime _now = DateTime.now();
  late DailyPrayerSchedule _schedule;
  DailyPrayerSchedule get schedule => _schedule;

  BanglaDate get banglaDate => BanglaDate.fromGregorian(_schedule.date);

  DateTime get currentLocationNow => engine.locationNow(_location, clockTick.value);

  bool get isMakruhNow => _schedule.makruh.isMakruhAt(currentLocationNow);

  Duration get timeToNextPrayer {
    final locNow = engine.locationNow(_location, clockTick.value);
    final diff = _schedule.nextPrayerTime.difference(locNow);
    return diff.isNegative ? Duration.zero : diff;
  }

  Duration get timeToCurrentPrayerEnd {
    final locNow = engine.locationNow(_location, clockTick.value);
    final endTime = _schedule.currentPrayerType == PrayerType.fajr
        ? _schedule.sunrise
        : _schedule.nextPrayerTime;
    final diff = endTime.difference(locNow);
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Position of the sun (day) or moon (night) on its arc, 0.0–1.0.
  ({bool isDay, double t}) get skyPosition {
    final now = currentLocationNow;
    final rise = _schedule.sunrise;
    final set = _schedule.iftar;
    double frac(DateTime a, DateTime b) =>
        (now.difference(a).inSeconds / b.difference(a).inSeconds)
            .clamp(0.0, 1.0);
    if (!now.isBefore(rise) && now.isBefore(set)) {
      return (isDay: true, t: frac(rise, set));
    }
    // Yesterday's sunset and tomorrow's sunrise are within a minute or two of
    // today's, which is far below one pixel on the arc.
    const day = Duration(days: 1);
    return now.isBefore(rise)
        ? (isDay: false, t: frac(set.subtract(day), rise))
        : (isDay: false, t: frac(set, rise.add(day)));
  }

  /// Fraction [0.0..1.0] elapsed in the current active Waqt, or null if between prayers.
  double? get currentWaqtProgress {
    final currentType = _schedule.currentPrayerType;
    if (currentType == null) return null;
    final currentItem =
        _schedule.prayers.firstWhere((p) => p.type == currentType);
    final start = currentItem.startTime;
    final end = currentItem.endTime;
    final totalMs = end.difference(start).inMilliseconds;
    if (totalMs <= 0) return null;
    final locNow = engine.locationNow(_location, clockTick.value);
    final elapsedMs = locNow.difference(start).inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }

  Future<void> init({bool startTicker = true, bool loadAssets = true}) async {
    _tickerEnabled = startTicker;
    _recomputeSchedule();

    _prefs = await SharedPreferences.getInstance();
    _loadPrefs();

    if (loadAssets) {
      final results = await Future.wait([
        repository.loadLocations(),
        repository.loadDuas(),
        repository.loadDailyAyahs(),
        repository.loadDailyDhikr(),
        repository.loadAsma(),
        repository.loadSurahs(),
        repository.loadDailyHadith(),
      ]);
      _locations = results[0] as List<LocationEntry>;
      _duas = results[1] as List<DuaEntry>;
      _dailyAyahs = results[2] as List<DailyAyah>;
      _dailyDhikr = results[3] as List<DailyDhikr>;
      _asmaList = results[4] as List<AsmaEntry>;
      _surahs = results[5] as List<SurahEntry>;
      _dailyHadiths = results[6] as List<DailyHadith>;

      final savedLocId = _prefs?.getString('location_id') ?? 'bd_dhaka';
      _location = _locations.firstWhere(
        (l) => l.id == savedLocId,
        orElse: () => LocationEntry.defaultDhaka,
      );
      unawaited(_initNotificationsOnLaunch());
    }

    _recomputeSchedule();
    _isReady = true;
    notifyListeners();
    unawaited(_syncHomeWidget());

    if (_tickerEnabled && _inForeground) {
      _startTicker();
    }
  }

  Future<void> _initNotificationsOnLaunch() async {
    final askedBefore = _prefs?.getBool('asked_notif_perm') ?? false;
    if (!askedBefore) {
      await _prefs?.setBool('asked_notif_perm', true);
      final granted = await AzanScheduler.instance.checkPermission();
      if (!granted) {
        await AzanScheduler.instance.requestPermissions();
      }
    }
    await refreshNotificationPermission();
    await _syncNotifications();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final prevCurrent = _schedule.currentPrayerType;
      final prevNext = _schedule.nextPrayerType;
      final prevMakruh = _schedule.makruh.isMakruhAt(
        engine.locationNow(_location, _now),
      );
      final now = DateTime.now();
      _now = now;
      clockTick.value = now;

      final locNow = engine.locationNow(_location, now);
      final nowMakruh = _schedule.makruh.isMakruhAt(locNow);

      // Only trigger full tree rebuild on Waqt transitions or Makruh state changes.
      if (!locNow.isBefore(_schedule.nextPrayerTime) ||
          (prevCurrent == PrayerType.fajr && !locNow.isBefore(_schedule.sunrise)) ||
          prevMakruh != nowMakruh) {
        _recomputeSchedule();
        notifyListeners();
        if (_schedule.currentPrayerType != prevCurrent ||
            _schedule.nextPrayerType != prevNext) {
          unawaited(_syncHomeWidget());
          unawaited(_syncNotifications());
        }
      }
    });
  }

  void setAppForeground(bool inForeground) {
    if (_inForeground == inForeground) return;
    _inForeground = inForeground;
    if (!inForeground) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      final prevCurrent = _schedule.currentPrayerType;
      final prevNext = _schedule.nextPrayerType;
      _recomputeSchedule();
      clockTick.value = _now;
      notifyListeners();
      unawaited(refreshNotificationPermission());
      if (_schedule.currentPrayerType != prevCurrent ||
          _schedule.nextPrayerType != prevNext) {
        unawaited(_syncHomeWidget());
        unawaited(_syncNotifications());
      }
      if (_tickerEnabled) {
        _startTicker();
      }
    }
  }

  Future<void> refreshNotificationPermission() async {
    final prevGranted = _hasNotificationPermission;
    final prevExact = _canScheduleExactAlarms;
    final granted = await AzanScheduler.instance.checkPermission();
    final exact = await AzanScheduler.instance.canScheduleExactAlarms();
    final count = await AzanScheduler.instance.pendingCount();

    if (_hasNotificationPermission != granted ||
        _canScheduleExactAlarms != exact ||
        _scheduledNotificationsCount != count) {
      _hasNotificationPermission = granted;
      _canScheduleExactAlarms = exact;
      _scheduledNotificationsCount = count;
      notifyListeners();
    }
    if ((!prevGranted && granted) || (!prevExact && exact)) {
      await _syncNotifications();
    }
  }

  void dismissNotificationBanner() {
    _permissionBannerDismissed = true;
    notifyListeners();
  }

  void _loadPrefs() {
    final p = _prefs;
    if (p == null) return;

    final langCode = p.getString('language');
    if (langCode == 'bn') _language = AppLanguage.bn;

    final themeIdx = p.getInt('theme_pref');
    if (themeIdx != null &&
        themeIdx >= 0 &&
        themeIdx < AppThemePreference.values.length) {
      _themePreference = AppThemePreference.values[themeIdx];
    }

    final accentIdx = p.getInt('accent');
    if (accentIdx != null &&
        accentIdx >= 0 &&
        accentIdx < AccentPalette.values.length) {
      _accent = AccentPalette.values[accentIdx];
    }
    _glassEffects = p.getBool('glass_effects') ?? true;
    _zakatInputs = ZakatInputs.decode(p.getString('zakat_inputs'));
    _ayahBookmarks.addAll(p.getStringList('ayah_bookmarks') ?? const []);
    for (final key in p.getKeys()) {
      if (key.startsWith('surah_last_')) {
        final surah = int.tryParse(key.substring(11));
        final ayah = p.getInt(key);
        if (surah != null && ayah != null) _lastReadAyah[surah] = ayah;
      }
    }

    final methodIdx = p.getInt('calc_method');
    if (methodIdx != null &&
        methodIdx >= 0 &&
        methodIdx < WaqtCalcMethod.values.length) {
      _calcMethod = WaqtCalcMethod.values[methodIdx];
    }

    final madhabIdx = p.getInt('madhab');
    if (madhabIdx != null &&
        madhabIdx >= 0 &&
        madhabIdx < AsrMadhab.values.length) {
      _madhab = AsrMadhab.values[madhabIdx];
    }

    _hijriOffsetDays = (p.getInt('hijri_offset') ?? 0).clamp(-2, 2);
    _showBanglaDate = p.getBool('show_bangla_date') ?? true;

    final soundIdx = p.getInt('notif_sound');
    if (soundIdx != null &&
        soundIdx >= 0 &&
        soundIdx < NotificationSoundMode.values.length) {
      _soundMode = NotificationSoundMode.values[soundIdx];
    }

    _preJamatMinutes = p.getInt('pre_jamat_min') ?? 10;
    _sehriIftarAlerts = p.getBool('sehri_iftar_alerts') ?? false;

    for (final prayer in PrayerType.values) {
      final modeIdx = p.getInt('jamat_mode_${prayer.name}');
      if (modeIdx != null &&
          modeIdx >= 0 &&
          modeIdx < JamatMode.values.length) {
        _jamatConfigs[prayer] = JamatConfig(
          mode: JamatMode.values[modeIdx],
          offsetMinutes: p.getInt('jamat_off_${prayer.name}') ??
              (PrayerTimeEngine.defaultJamatConfigs[prayer]?.offsetMinutes ??
                  15),
          fixedHour: p.getInt('jamat_fh_${prayer.name}') ?? 13,
          fixedMinute: p.getInt('jamat_fm_${prayer.name}') ?? 30,
        );
      } else {
        final legacyKey = 'jamat_${prayer.name}';
        if (p.containsKey(legacyKey)) {
          final val = p.getInt(legacyKey);
          _jamatConfigs[prayer] = (val == null || val < 0)
              ? const JamatConfig(mode: JamatMode.off)
              : JamatConfig(mode: JamatMode.offset, offsetMinutes: val);
        }
      }

      final keyRem = 'rem_${prayer.name}';
      if (p.containsKey(keyRem)) {
        _reminderToggles[prayer] = p.getBool(keyRem) ?? true;
      }
    }

    final jumuahModeIdx = p.getInt('jumuah_mode');
    if (jumuahModeIdx != null &&
        jumuahModeIdx >= 0 &&
        jumuahModeIdx < JamatMode.values.length) {
      _fridayJumuahConfig = JamatConfig(
        mode: JamatMode.values[jumuahModeIdx],
        offsetMinutes: p.getInt('jumuah_off') ?? 30,
        fixedHour: p.getInt('jumuah_fh') ?? 13,
        fixedMinute: p.getInt('jumuah_fm') ?? 30,
      );
    }

    final favs = p.getStringList('fav_duas');
    if (favs != null) {
      _favoriteDuaIds
        ..clear()
        ..addAll(favs);
    }

    _duaArabicSize = (p.getDouble('dua_arabic_size') ?? 22.0).clamp(18.0, 32.0);
    _tasbihCount = p.getInt('tasbih_count') ?? 0;
    _tasbihTarget = p.getInt('tasbih_target') ?? 33;
    _tasbihTotal = p.getInt('tasbih_total') ?? 0;

    final wtIdx = p.getInt('widget_theme');
    if (wtIdx != null &&
        wtIdx >= 0 &&
        wtIdx < WidgetThemeMode.values.length) {
      _widgetTheme = WidgetThemeMode.values[wtIdx];
    }
    _ongoingWaqtNotif = p.getBool('ongoing_waqt_notif') ?? false;

    for (final prayer in PrayerType.values) {
      final psIdx = p.getInt('sound_${prayer.name}');
      if (psIdx != null &&
          psIdx >= 0 &&
          psIdx < NotificationSoundMode.values.length) {
        _prayerSounds[prayer] = NotificationSoundMode.values[psIdx];
      }
      _qazaCounts[prayer] = (p.getInt('qaza_${prayer.name}') ?? 0).clamp(0, 99999);
    }

    final fastList = p.getStringList('fasting_dates');
    if (fastList != null) {
      _fastingDates
        ..clear()
        ..addAll(fastList);
    }

    for (final key in p.getKeys()) {
      if (key.startsWith('salah_')) {
        final raw = p.getInt(key);
        if (raw != null && raw >= 0 && raw < SalahStatus.values.length) {
          _salahLogs[key.substring(6)] = SalahStatus.values[raw];
        }
      }
    }

    final jumuahKeys = p.getStringList('jumuah_done');
    if (jumuahKeys != null) {
      _jumuahDoneKeys
        ..clear()
        ..addAll(jumuahKeys);
    }

    _quranPagesRead = (p.getInt('quran_pages_read') ?? 0).clamp(0, 604);
    _quranDailyGoal = (p.getInt('quran_daily_goal') ?? 5).clamp(1, 60);
    _quranTodayPages = (p.getInt('quran_today_pages') ?? 0).clamp(0, 604);
    _quranTodayKey = p.getString('quran_today_key') ?? '';

    for (final cat in AmlCategory.values) {
      final t = p.getInt('aml_target_${cat.name}');
      if (t != null && t > 0) {
        _amlTargets[cat] = t.clamp(1, 10000);
      }
    }
    for (final key in p.getKeys()) {
      if (key.startsWith('aml_c_')) {
        final v = p.getInt(key);
        if (v != null && v >= 0) {
          _amlCounts[key.substring(6)] = v;
        }
      }
    }
  }

  void _recomputeSchedule() {
    _now = DateTime.now();
    clockTick.value = _now;
    _schedule = engine.computeSchedule(
      location: _location,
      now: _now,
      method: _calcMethod,
      madhab: _madhab,
      hijriOffsetDays: _hijriOffsetDays,
      jamatConfigs: _jamatConfigs,
      fridayJumuahConfig: _fridayJumuahConfig,
      reminderToggles: _reminderToggles,
    );
  }

  Future<void> _syncNotifications() async {
    final prayerSoundMap = {
      for (final p in PrayerType.values) p: soundModeFor(p),
    };
    final count = await AzanScheduler.instance.rescheduleWeek(
      engine: engine,
      location: _location,
      method: _calcMethod,
      madhab: _madhab,
      hijriOffsetDays: _hijriOffsetDays,
      jamatConfigs: _jamatConfigs,
      fridayJumuahConfig: _fridayJumuahConfig,
      reminderToggles: _reminderToggles,
      language: _language,
      soundMode: _soundMode,
      prayerSounds: prayerSoundMap,
      preJamatMinutes: _preJamatMinutes,
      sehriIftarAlerts: _sehriIftarAlerts,
    );
    unawaited(_syncOngoingNotification());
    if (_scheduledNotificationsCount != count) {
      _scheduledNotificationsCount = count;
      notifyListeners();
    }
  }

  Future<void> _syncOngoingNotification() async {
    if (!_ongoingWaqtNotif) {
      await AzanScheduler.instance.cancelOngoingWaqt();
      return;
    }
    final sch = _schedule;
    final isFriday = sch.date.weekday == DateTime.friday;
    final currentType = sch.currentPrayerType;
    final currentItem = currentType == null
        ? null
        : sch.prayers.firstWhere((p) => p.type == currentType);
    final hasCurrent = currentItem != null;
    final title = hasCurrent
        ? '${s.prayerName(currentItem.type, isFriday: isFriday)} • ${s.formatTimeRange(currentItem.startTime, currentItem.endTime)}'
        : '${s.nextLabel}: ${s.prayerName(sch.nextPrayerType, isFriday: isFriday)} ${s.formatTime(sch.nextPrayerTime)}';
    final parts = <String>[];
    if (hasCurrent && currentItem.jamatTime != null) {
      parts.add('${s.jamat}: ${s.formatTime(currentItem.jamatTime!)}');
    }
    parts.add(
      '${s.nextLabel}: ${s.prayerName(sch.nextPrayerType, isFriday: isFriday)} ${s.formatTime(sch.nextPrayerTime)}',
    );
    await AzanScheduler.instance.showOngoingWaqt(
      title: title,
      body: parts.join(' • '),
    );
  }

  Future<void> _syncHomeWidget() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final sch = _schedule;
      final isFriday = sch.date.weekday == DateTime.friday;
      final currentType = sch.currentPrayerType;
      final currentItem = currentType == null
          ? null
          : sch.prayers.firstWhere((p) => p.type == currentType);
      final hasCurrent = currentItem != null;
      final mainPrayer = s.prayerName(
        hasCurrent ? currentItem.type : sch.nextPrayerType,
        isFriday: isFriday,
      );
      final mainTimeRange = hasCurrent
          ? s.formatTimeRange(currentItem.startTime, currentItem.endTime)
          : s.formatTime(sch.nextPrayerTime);
      final jamatDt = hasCurrent
          ? (currentItem.jamatTime ?? sch.nextJamatTime)
          : sch.nextJamatTime;
      final jamatText =
          jamatDt != null ? '${s.jamat}: ${s.formatTime(jamatDt)}' : '';
      final nextLine =
          '${s.nextLabel}: ${s.prayerName(sch.nextPrayerType, isFriday: isFriday)} ${s.formatTime(sch.nextPrayerTime)}';

      final offset = Duration(minutes: (_location.offsetHours * 60).round());
      final nowUtc = DateTime.now().toUtc();
      final locNow = nowUtc.add(offset);
      final entries = <Map<String, dynamic>>[];

      for (var day = 0; day < 7; day++) {
        final dayDate = DateTime.utc(locNow.year, locNow.month, locNow.day)
            .add(Duration(days: day, hours: 12));
        final dayFri = dayDate.weekday == DateTime.friday;
        final dSch = engine.computeSchedule(
          location: _location,
          now: dayDate,
          method: _calcMethod,
          madhab: _madhab,
          hijriOffsetDays: _hijriOffsetDays,
          jamatConfigs: _jamatConfigs,
          fridayJumuahConfig: _fridayJumuahConfig,
          reminderToggles: _reminderToggles,
        );
        final nextDaySch = engine.computeSchedule(
          location: _location,
          now: dayDate.add(const Duration(days: 1)),
          method: _calcMethod,
          madhab: _madhab,
          hijriOffsetDays: _hijriOffsetDays,
          jamatConfigs: _jamatConfigs,
          fridayJumuahConfig: _fridayJumuahConfig,
          reminderToggles: _reminderToggles,
        );

        for (var i = 0; i < dSch.prayers.length; i++) {
          final p = dSch.prayers[i];
          final nextP = (i + 1 < dSch.prayers.length)
              ? dSch.prayers[i + 1]
              : nextDaySch.prayers[0];
          final nextIsFri = (i + 1 < dSch.prayers.length)
              ? dayFri
              : (dayDate.add(const Duration(days: 1)).weekday == DateTime.friday);

          entries.add({
            'atMillis': p.startTime.subtract(offset).millisecondsSinceEpoch,
            'label': s.currentWaqt,
            'prayer': s.prayerName(p.type, isFriday: dayFri),
            'time': s.formatTimeRange(p.startTime, p.endTime),
            'jamat': p.jamatTime != null
                ? '${s.jamat}: ${s.formatTime(p.jamatTime!)}'
                : '',
            'nextLine':
                '${s.nextLabel}: ${s.prayerName(nextP.type, isFriday: nextIsFri)} ${s.formatTime(nextP.startTime)}',
          });

          // Between Fajr end (Sunrise) and Dhuhr start, show Next Prayer = Dhuhr/Jumu'ah.
          if (p.type == PrayerType.fajr) {
            final dhuhr = dSch.prayers[1];
            entries.add({
              'atMillis': dSch.sunrise.subtract(offset).millisecondsSinceEpoch,
              'label': s.nextPrayer,
              'prayer': s.prayerName(dhuhr.type, isFriday: dayFri),
              'time': s.formatTime(dhuhr.startTime),
              'jamat': dhuhr.jamatTime != null
                  ? '${s.jamat}: ${s.formatTime(dhuhr.jamatTime!)}'
                  : '',
              'nextLine':
                  '${s.sunrise}: ${s.formatTime(dSch.sunrise)}',
            });
          }
        }
      }

      entries.sort(
        (a, b) => (a['atMillis'] as int).compareTo(b['atMillis'] as int),
      );

      await _widgetChannel.invokeMethod('updateWidget', {
        'theme': _widgetTheme.name,
        'location': _location.displayName(s.isBn),
        'hijri': s.formatHijri(sch.hijriDay, sch.hijriMonth, sch.hijriYear),
        'label': hasCurrent ? s.currentWaqt : s.nextPrayer,
        'prayer': mainPrayer,
        'time': mainTimeRange,
        'jamat': jamatText,
        'nextLine': nextLine,
        'scheduleJson': jsonEncode(entries),
      });
    } catch (_) {
      // Safe no-op in tests or when widget channel isn't attached.
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    await _prefs?.setString('language', lang.name);
    unawaited(_syncHomeWidget());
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

  Future<void> setAccent(AccentPalette palette) async {
    if (_accent == palette) return;
    _accent = palette;
    notifyListeners();
    await _prefs?.setInt('accent', palette.index);
  }

  Future<void> setGlassEffects(bool enabled) async {
    _glassEffects = enabled;
    notifyListeners();
    await _prefs?.setBool('glass_effects', enabled);
  }

  Future<void> setZakatInputs(ZakatInputs inputs) async {
    _zakatInputs = inputs;
    notifyListeners();
    await _prefs?.setString('zakat_inputs', inputs.encode());
  }

  Future<void> toggleAyahBookmark(int surah, int ayah) async {
    final key = '$surah:$ayah';
    if (!_ayahBookmarks.remove(key)) _ayahBookmarks.add(key);
    notifyListeners();
    await _prefs?.setStringList('ayah_bookmarks', _ayahBookmarks.toList());
  }

  Future<void> setLastReadAyah(int surah, int ayah) async {
    _lastReadAyah[surah] = ayah;
    notifyListeners();
    await _prefs?.setInt('surah_last_$surah', ayah);
  }

  /// All user data as portable JSON text.
  String exportBackup() {
    final p = _prefs;
    return BackupCodec.encode({
      if (p != null)
        for (final key in p.getKeys()) key: p.get(key),
    });
  }

  /// Replaces all user data with [text]. Returns false, changing nothing, if
  /// the text is not a valid backup.
  Future<bool> importBackup(String text) async {
    final p = _prefs;
    final data = BackupCodec.decode(text);
    if (p == null || data == null) return false;

    for (final key in p.getKeys().where(BackupCodec.isUserData).toList()) {
      await p.remove(key);
    }
    for (final MapEntry(:key, :value) in data.entries) {
      switch (value) {
        case final bool v:
          await p.setBool(key, v);
        case final int v:
          await p.setInt(key, v);
        case final double v:
          await p.setDouble(key, v);
        case final String v:
          await p.setString(key, v);
        case final List<String> v:
          await p.setStringList(key, v);
      }
    }

    _resetToDefaults();
    _loadPrefs();
    final savedLocId = p.getString('location_id');
    _location = _locations.firstWhere(
      (l) => l.id == savedLocId,
      orElse: () => LocationEntry.defaultDhaka,
    );
    _recomputeSchedule();
    notifyListeners();
    unawaited(_syncHomeWidget());
    unawaited(_syncNotifications());
    return true;
  }

  /// [_loadPrefs] only overwrites keys that exist, so clear everything first.
  void _resetToDefaults() {
    _language = AppLanguage.en;
    _themePreference = AppThemePreference.system;
    _calcMethod = WaqtCalcMethod.islamicFoundationBd;
    _madhab = AsrMadhab.hanafi;
    _soundMode = NotificationSoundMode.azanChime;
    _widgetTheme = WidgetThemeMode.emerald;
    _accent = AccentPalette.emerald;
    _fridayJumuahConfig = PrayerTimeEngine.defaultFridayJumuahConfig;
    _jamatConfigs
      ..clear()
      ..addAll(PrayerTimeEngine.defaultJamatConfigs);
    for (final prayer in PrayerType.values) {
      _reminderToggles[prayer] = true;
    }
    _amlTargets.addAll(_defaultAmlTargets);
    _prayerSounds.clear();
    _favoriteDuaIds.clear();
    _fastingDates.clear();
    _salahLogs.clear();
    _jumuahDoneKeys.clear();
    _amlCounts.clear();
    _ayahBookmarks.clear();
    _lastReadAyah.clear();
  }

  Future<AppThemePreference> cycleTheme() async {
    final next = switch (_themePreference) {
      AppThemePreference.system => AppThemePreference.amoled,
      AppThemePreference.amoled => AppThemePreference.light,
      AppThemePreference.light => AppThemePreference.system,
    };
    await setThemePreference(next);
    return next;
  }

  Future<void> setLocation(LocationEntry loc) async {
    _location = loc;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setString('location_id', loc.id);
    unawaited(_syncHomeWidget());
    unawaited(_syncNotifications());
  }

  Future<void> setCalcMethod(WaqtCalcMethod method) async {
    _calcMethod = method;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('calc_method', method.index);
    unawaited(_syncHomeWidget());
    unawaited(_syncNotifications());
  }

  Future<void> setMadhab(AsrMadhab madhab) async {
    _madhab = madhab;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('madhab', madhab.index);
    unawaited(_syncHomeWidget());
    unawaited(_syncNotifications());
  }

  Future<void> setHijriOffset(int days) async {
    final clamped = days.clamp(-2, 2);
    _hijriOffsetDays = clamped;
    _recomputeSchedule();
    notifyListeners();
    await _prefs?.setInt('hijri_offset', clamped);
    unawaited(_syncHomeWidget());
  }

  Future<void> setShowBanglaDate(bool show) async {
    _showBanglaDate = show;
    notifyListeners();
    await _prefs?.setBool('show_bangla_date', show);
  }

  Future<void> setSoundMode(NotificationSoundMode mode) async {
    _soundMode = mode;
    notifyListeners();
    await _prefs?.setInt('notif_sound', mode.index);
    unawaited(_syncNotifications());
  }

  Future<void> setPreJamatMinutes(int minutes) async {
    _preJamatMinutes = minutes;
    notifyListeners();
    await _prefs?.setInt('pre_jamat_min', minutes);
    unawaited(_syncNotifications());
  }

  Future<void> setSehriIftarAlerts(bool enabled) async {
    _sehriIftarAlerts = enabled;
    notifyListeners();
    await _prefs?.setBool('sehri_iftar_alerts', enabled);
    unawaited(_syncNotifications());
  }

  JamatConfig jamatConfigFor(PrayerType type, {required bool isFriday}) {
    if (isFriday && type == PrayerType.dhuhr) {
      return _fridayJumuahConfig;
    }
    return _jamatConfigs[type] ?? const JamatConfig(mode: JamatMode.off);
  }

  Future<void> setJamatConfig(
    PrayerType type,
    JamatConfig config, {
    bool isFridayJumuah = false,
  }) async {
    if (isFridayJumuah && type == PrayerType.dhuhr) {
      _fridayJumuahConfig = config;
      _recomputeSchedule();
      notifyListeners();
      await _prefs?.setInt('jumuah_mode', config.mode.index);
      await _prefs?.setInt('jumuah_off', config.offsetMinutes);
      await _prefs?.setInt('jumuah_fh', config.fixedHour);
      await _prefs?.setInt('jumuah_fm', config.fixedMinute);
    } else {
      _jamatConfigs[type] = config;
      _recomputeSchedule();
      notifyListeners();
      await _prefs?.setInt('jamat_mode_${type.name}', config.mode.index);
      await _prefs?.setInt('jamat_off_${type.name}', config.offsetMinutes);
      await _prefs?.setInt('jamat_fh_${type.name}', config.fixedHour);
      await _prefs?.setInt('jamat_fm_${type.name}', config.fixedMinute);
    }
    unawaited(_syncHomeWidget());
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

  Future<void> toggleFavoriteDua(String id) async {
    if (_favoriteDuaIds.contains(id)) {
      _favoriteDuaIds.remove(id);
    } else {
      _favoriteDuaIds.add(id);
    }
    notifyListeners();
    await _prefs?.setStringList('fav_duas', _favoriteDuaIds.toList());
  }

  Future<void> setDuaArabicSize(double size) async {
    _duaArabicSize = size.clamp(18.0, 32.0);
    notifyListeners();
    await _prefs?.setDouble('dua_arabic_size', _duaArabicSize);
  }

  Future<bool> requestNotificationPermissions() async {
    final granted = await AzanScheduler.instance.requestPermissions();
    _hasNotificationPermission = granted;
    _permissionBannerDismissed = false;
    notifyListeners();
    await _syncNotifications();
    return granted;
  }

  Future<bool> requestExactAlarmPermission() async {
    final exact = await AzanScheduler.instance.requestExactAlarmPermission();
    _canScheduleExactAlarms = exact;
    notifyListeners();
    await _syncNotifications();
    return exact;
  }

  Future<bool> sendTestNotification() async {
    final ok = await AzanScheduler.instance.sendTestNotification(
      language: _language,
      soundMode: _soundMode,
    );
    await refreshNotificationPermission();
    return ok;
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

  Future<void> setPrayerSoundMode(
    PrayerType type,
    NotificationSoundMode mode,
  ) async {
    _prayerSounds[type] = mode;
    notifyListeners();
    await _prefs?.setInt('sound_${type.name}', mode.index);
    unawaited(_syncNotifications());
  }

  Future<void> setWidgetTheme(WidgetThemeMode mode) async {
    if (_widgetTheme == mode) return;
    _widgetTheme = mode;
    notifyListeners();
    await _prefs?.setInt('widget_theme', mode.index);
    unawaited(_syncHomeWidget());
  }

  Future<void> setOngoingWaqtNotif(bool enabled) async {
    _ongoingWaqtNotif = enabled;
    notifyListeners();
    await _prefs?.setBool('ongoing_waqt_notif', enabled);
    await _syncOngoingNotification();
  }

  Future<void> toggleFasting(DateTime date) async {
    final key = _dateKey(date);
    if (_fastingDates.contains(key)) {
      _fastingDates.remove(key);
    } else {
      _fastingDates.add(key);
    }
    notifyListeners();
    await _prefs?.setStringList('fasting_dates', _fastingDates.toList());
  }

  Future<void> setSalahStatus(
    DateTime date,
    PrayerType prayer,
    SalahStatus status,
  ) async {
    final key = '${_dateKey(date)}_${prayer.name}';
    final prev = _salahLogs[key] ?? SalahStatus.none;
    if (prev == status) return;
    _salahLogs[key] = status;
    // Automatically track Qaza count when marking/unmarking a prayer as missed.
    if (prev != SalahStatus.missed && status == SalahStatus.missed) {
      _qazaCounts[prayer] = (_qazaCounts[prayer] ?? 0) + 1;
      await _prefs?.setInt('qaza_${prayer.name}', _qazaCounts[prayer]!);
    } else if (prev == SalahStatus.missed && status != SalahStatus.missed) {
      final dec = (_qazaCounts[prayer] ?? 0) - 1;
      _qazaCounts[prayer] = dec < 0 ? 0 : dec;
      await _prefs?.setInt('qaza_${prayer.name}', _qazaCounts[prayer]!);
    }
    notifyListeners();
    await _prefs?.setInt('salah_$key', status.index);
  }

  Future<void> adjustQaza(PrayerType prayer, int delta) async {
    final next = ((_qazaCounts[prayer] ?? 0) + delta).clamp(0, 99999);
    _qazaCounts[prayer] = next;
    notifyListeners();
    await _prefs?.setInt('qaza_${prayer.name}', next);
  }

  /// Returns (offeredOrJamatCount, jamatCount, totalTrackedSlots) across the last 7 days.
  ({int offered, int jamat, int total}) weeklySalahSummary(DateTime today) {
    var offered = 0;
    var jamat = 0;
    for (var i = 0; i < 7; i++) {
      final d = today.subtract(Duration(days: i));
      for (final p in PrayerType.values) {
        final st = salahStatus(d, p);
        if (st == SalahStatus.offered) {
          offered++;
        } else if (st == SalahStatus.jamat) {
          offered++;
          jamat++;
        }
      }
    }
    return (offered: offered, jamat: jamat, total: 35);
  }

  /// Uses native Android LocationManager (no extra plugin) to pick the nearest district/city offline.
  /// Returns the matched LocationEntry, or null on error/unsupported platform.
  Future<LocationEntry?> detectNearestLocationWithGps() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final res =
          await _locationChannel.invokeMapMethod<String, dynamic>('getCurrentLocation');
      if (res == null) return null;
      final lat = (res['lat'] as num?)?.toDouble();
      final lon = (res['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) return null;

      LocationEntry nearest = _locations.first;
      var bestDist = double.infinity;
      for (final loc in _locations) {
        final d = _haversineKm(lat, lon, loc.lat, loc.lon);
        if (d < bestDist) {
          bestDist = d;
          nearest = loc;
        }
      }
      await setLocation(nearest);
      return nearest;
    } catch (_) {
      return null;
    }
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  Future<void> toggleJumuahItem(DateTime date, String itemId) async {
    final key = '${_dateKey(date)}_$itemId';
    if (_jumuahDoneKeys.contains(key)) {
      _jumuahDoneKeys.remove(key);
    } else {
      _jumuahDoneKeys.add(key);
    }
    notifyListeners();
    await _prefs?.setStringList('jumuah_done', _jumuahDoneKeys.toList());
  }

  Future<void> addQuranPages(int delta) async {
    final todayKey = _dateKey(_schedule.date);
    if (_quranTodayKey != todayKey) {
      _quranTodayKey = todayKey;
      _quranTodayPages = 0;
    }
    final nextTotal = (_quranPagesRead + delta).clamp(0, 604);
    final applied = nextTotal - _quranPagesRead;
    _quranPagesRead = nextTotal;
    _quranTodayPages = (_quranTodayPages + applied).clamp(0, 604);
    notifyListeners();
    await _prefs?.setInt('quran_pages_read', _quranPagesRead);
    await _prefs?.setInt('quran_today_pages', _quranTodayPages);
    await _prefs?.setString('quran_today_key', _quranTodayKey);
  }

  Future<void> setQuranDailyGoal(int pages) async {
    _quranDailyGoal = pages.clamp(1, 60);
    notifyListeners();
    await _prefs?.setInt('quran_daily_goal', _quranDailyGoal);
  }

  Future<void> resetQuranProgress() async {
    _quranPagesRead = 0;
    _quranTodayPages = 0;
    notifyListeners();
    await _prefs?.setInt('quran_pages_read', 0);
    await _prefs?.setInt('quran_today_pages', 0);
  }

  Future<void> incrementAml(
    AmlCategory cat, {
    int delta = 1,
    DateTime? date,
  }) async {
    final targetDate = date ?? _schedule.date;
    if (cat == AmlCategory.quran) {
      await addQuranPages(delta);
      return;
    }
    final key = '${_dateKey(targetDate)}_${cat.name}';
    final next = ((_amlCounts[key] ?? 0) + delta).clamp(0, 100000);
    _amlCounts[key] = next;
    notifyListeners();
    await _prefs?.setInt('aml_c_$key', next);
  }

  Future<void> setAmlTarget(AmlCategory cat, int target) async {
    final clamped = target.clamp(1, 10000);
    if (cat == AmlCategory.quran) {
      await setQuranDailyGoal(clamped.clamp(1, 60));
      return;
    }
    _amlTargets[cat] = clamped;
    notifyListeners();
    await _prefs?.setInt('aml_target_${cat.name}', clamped);
  }

  Future<void> resetTodayAml() async {
    final today = _schedule.date;
    final todayKey = _dateKey(today);
    for (final cat in AmlCategory.values) {
      if (cat == AmlCategory.quran) {
        _quranTodayPages = 0;
        _quranTodayKey = todayKey;
        await _prefs?.setInt('quran_today_pages', 0);
        await _prefs?.setString('quran_today_key', todayKey);
      } else {
        final key = '${todayKey}_${cat.name}';
        _amlCounts[key] = 0;
        await _prefs?.setInt('aml_c_$key', 0);
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    clockTick.dispose();
    super.dispose();
  }
}
