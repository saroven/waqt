import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/core/calendar/bangla_date.dart';
import 'package:waqt/core/l10n/app_strings.dart';
import 'package:waqt/core/models/dua_entry.dart';
import 'package:waqt/core/models/location_entry.dart';
import 'package:waqt/core/models/prayer_schedule.dart';
import 'package:waqt/core/prayer/prayer_time_engine.dart';
import 'package:waqt/core/state/app_state.dart';
import 'package:waqt/main.dart';

void main() {
  group('PrayerTimeEngine (Offline)', () {
    final engine = PrayerTimeEngine();
    const dhaka = LocationEntry.defaultDhaka;

    test('computes chronological Dhaka prayer times, Makruh windows, and Qibla', () {
      // Midday in Dhaka on Friday 2026-12-25
      final noonDhaka = DateTime.utc(2026, 12, 25, 12, 29);
      final schedule = engine.computeSchedule(
        location: dhaka,
        now: noonDhaka,
        method: WaqtCalcMethod.islamicFoundationBd,
        madhab: AsrMadhab.hanafi,
        hijriOffsetDays: 0,
        jamatConfigs: PrayerTimeEngine.defaultJamatConfigs,
        fridayJumuahConfig: PrayerTimeEngine.defaultFridayJumuahConfig,
        reminderToggles: {for (final p in PrayerType.values) p: true},
      );

      final fajr = schedule.prayers[0].startTime;
      final dhuhr = schedule.prayers[1].startTime;
      final asr = schedule.prayers[2].startTime;
      final maghrib = schedule.prayers[3].startTime;
      final isha = schedule.prayers[4].startTime;

      expect(fajr.isBefore(schedule.sunrise), isTrue);
      expect(schedule.sunrise.isBefore(dhuhr), isTrue);
      expect(dhuhr.isBefore(asr), isTrue);
      expect(asr.isBefore(maghrib), isTrue);
      expect(maghrib.isBefore(isha), isTrue);

      // Friday Jumu'ah fixed time 1:30 PM (13:30)
      expect(schedule.currentPrayerType, PrayerType.dhuhr);
      expect(schedule.prayers[1].jamatTime?.hour, 13);
      expect(schedule.prayers[1].jamatTime?.minute, 30);

      // Makruh windows
      expect(schedule.makruh.isMakruhAt(schedule.sunrise.add(const Duration(minutes: 5))), isTrue);
      expect(schedule.makruh.isMakruhAt(dhuhr.subtract(const Duration(minutes: 2))), isTrue);
      expect(schedule.makruh.isMakruhAt(maghrib.subtract(const Duration(minutes: 5))), isTrue);
      expect(schedule.makruh.isMakruhAt(noonDhaka), isFalse);

      // Qibla from Dhaka to Makkah is ~277.6°
      expect(schedule.qiblaBearing, inInclusiveRange(275.0, 281.0));
    });

    test('rolls over to next day Fajr after Isha', () {
      final lateNightDhaka = DateTime.utc(2026, 6, 21, 23, 0);
      final schedule = engine.computeSchedule(
        location: dhaka,
        now: lateNightDhaka,
        method: WaqtCalcMethod.islamicFoundationBd,
        madhab: AsrMadhab.hanafi,
        hijriOffsetDays: 0,
        jamatConfigs: PrayerTimeEngine.defaultJamatConfigs,
        fridayJumuahConfig: PrayerTimeEngine.defaultFridayJumuahConfig,
        reminderToggles: {for (final p in PrayerType.values) p: true},
      );

      expect(schedule.currentPrayerType, PrayerType.isha);
      expect(schedule.nextPrayerType, PrayerType.fajr);
      expect(schedule.nextPrayerTime.day, 22);
    });

    test('applies Hijri adjustment offset cleanly', () {
      final date = DateTime.utc(2026, 12, 24, 12, 0);
      final base = engine.computeSchedule(
        location: dhaka,
        now: date,
        method: WaqtCalcMethod.islamicFoundationBd,
        madhab: AsrMadhab.hanafi,
        hijriOffsetDays: 0,
        jamatConfigs: const {},
        reminderToggles: const {},
      );
      final plusOne = engine.computeSchedule(
        location: dhaka,
        now: date,
        method: WaqtCalcMethod.islamicFoundationBd,
        madhab: AsrMadhab.hanafi,
        hijriOffsetDays: 1,
        jamatConfigs: const {},
        reminderToggles: const {},
      );
      expect(
        plusOne.hijriDay != base.hijriDay || plusOne.hijriMonth != base.hijriMonth,
        isTrue,
      );
    });
  });

  group('Bangabda Calendar', () {
    test('converts Pohela Boishakh and Poush dates accurately', () {
      final pohela = BanglaDate.fromGregorian(DateTime.utc(2026, 4, 14));
      expect(pohela.day, 1);
      expect(pohela.month, 1);
      expect(pohela.year, 1433);

      final dec25 = BanglaDate.fromGregorian(DateTime.utc(2026, 12, 25));
      expect(dec25.month, 9); // Poush
      expect(dec25.day, 10);
      expect(dec25.year, 1433);
    });
  });

  group('Offline Assets', () {
    test('locations.json contains all 64 Bangladesh districts plus global cities', () {
      final raw = File('assets/data/locations.json').readAsStringSync();
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => LocationEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      final bdCount = list.where((l) => l.country == 'Bangladesh').length;
      final globalCount = list.where((l) => l.country != 'Bangladesh').length;
      expect(bdCount, 64);
      expect(globalCount, greaterThanOrEqualTo(10));
    });

    test('duas.json parses cleanly with Arabic, EN, BN, and references', () {
      final raw = File('assets/data/duas.json').readAsStringSync();
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => DuaEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(list.length, greaterThanOrEqualTo(20));
      for (final d in list) {
        expect(d.arabic.isNotEmpty, isTrue);
        expect(d.meaningEn.isNotEmpty, isTrue);
        expect(d.meaningBn.isNotEmpty, isTrue);
        expect(d.reference.isNotEmpty, isTrue);
      }
    });
  });

  group('Localization & Digits', () {
    test('formats Bangla digits and Friday Jumu\'ah cleanly', () {
      final bn = AppStrings.of(AppLanguage.bn);
      expect(bn.formatDigits('05:23'), '০৫:২৩');
      expect(bn.prayerName(PrayerType.fajr), 'ফজর');
      expect(bn.prayerName(PrayerType.dhuhr, isFriday: true), 'জুমআ');
    });
  });

  testWidgets('Waqt boots in English, toggles to Bangla, and switches tabs',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init(startTicker: false, loadAssets: false);

    await tester.pumpWidget(WaqtApp(state: state));
    await tester.pump();

    // Default English
    expect(find.text('Dhaka'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Duas'), findsOneWidget);
    expect(find.text('Tools'), findsOneWidget);
    expect(find.text('বাংলা'), findsOneWidget);

    // Toggle to Bangla instantly
    await tester.tap(find.text('বাংলা'));
    await tester.pump();
    expect(find.text('ঢাকা'), findsOneWidget);
    expect(find.text('আজ'), findsOneWidget);
    expect(find.text('দোয়া'), findsOneWidget);
    expect(find.text('টুলস'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);

    // Switch back to English and navigate tabs
    await tester.tap(find.text('EN'));
    await tester.pump();
    await tester.tap(find.text('Tools'));
    await tester.pump();
    expect(find.text('Qibla Compass'), findsOneWidget);
    expect(find.text('Haptic Tasbih'), findsOneWidget);
  });
}
