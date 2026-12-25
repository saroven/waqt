import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/core/calendar/bangla_date.dart';
import 'package:waqt/core/l10n/app_strings.dart';
import 'package:waqt/core/models/daily_hadith.dart';
import 'package:waqt/core/models/daily_reflection.dart';
import 'package:waqt/core/models/dua_entry.dart';
import 'package:waqt/core/models/islamic_content.dart';
import 'package:waqt/core/models/location_entry.dart';
import 'package:waqt/core/models/prayer_schedule.dart';
import 'package:waqt/core/prayer/prayer_time_engine.dart';
import 'package:waqt/core/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waqt/main.dart';
import 'package:waqt/ui/screens/tasbih_screen.dart';

void main() {
  group('PrayerTimeEngine (Offline)', () {
    final engine = PrayerTimeEngine();
    const dhaka = LocationEntry.defaultDhaka;

    test('computes start/end ranges, per-Waqt Makruh windows, and Islamic midnight', () {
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

      final fajr = schedule.prayers[0];
      final dhuhr = schedule.prayers[1];
      final asr = schedule.prayers[2];
      final maghrib = schedule.prayers[3];
      final isha = schedule.prayers[4];

      // Start & End chaining
      expect(fajr.endTime, schedule.sunrise);
      expect(dhuhr.endTime, asr.startTime);
      expect(asr.endTime, maghrib.startTime);
      expect(maghrib.endTime, isha.startTime);
      expect(isha.endTime.day, 26); // Tomorrow's Fajr
      expect(isha.recommendedEnd, schedule.islamicMidnight);
      expect(maghrib.startTime.isBefore(schedule.islamicMidnight), isTrue);
      expect(schedule.islamicMidnight.isBefore(schedule.tahajjudTime), isTrue);

      // Per-Waqt Makruh attachments
      expect(fajr.makruhRelation, MakruhRelation.afterEnd);
      expect(dhuhr.makruhRelation, MakruhRelation.beforeStart);
      expect(asr.makruhRelation, MakruhRelation.beforeEnd);
      expect(maghrib.makruhRelation, MakruhRelation.none);
      expect(isha.makruhRelation, MakruhRelation.none);

      // Friday Jumu'ah fixed time 1:30 PM (13:30)
      expect(schedule.currentPrayerType, PrayerType.dhuhr);
      expect(dhuhr.jamatTime?.hour, 13);
      expect(dhuhr.jamatTime?.minute, 30);

      // Makruh windows active checks
      expect(schedule.makruh.isMakruhAt(schedule.sunrise.add(const Duration(minutes: 5))), isTrue);
      expect(schedule.makruh.isMakruhAt(dhuhr.startTime.subtract(const Duration(minutes: 2))), isTrue);
      expect(schedule.makruh.isMakruhAt(maghrib.startTime.subtract(const Duration(minutes: 5))), isTrue);
      expect(schedule.makruh.isMakruhAt(noonDhaka), isFalse);

      // Qibla from Dhaka to Makkah is ~277.6°
      expect(schedule.qiblaBearing, inInclusiveRange(275.0, 281.0));
    });

    test('validates fixed Jam\'at times against Waqt start and end', () {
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
      final dhuhr = schedule.prayers[1];

      expect(
        engine.validateJamat(
          dhuhr,
          const JamatConfig(mode: JamatMode.fixed, fixedHour: 11, fixedMinute: 0),
        ),
        JamatValidationError.beforeStart,
      );
      expect(
        engine.validateJamat(
          dhuhr,
          const JamatConfig(mode: JamatMode.fixed, fixedHour: 16, fixedMinute: 0),
        ),
        JamatValidationError.afterEnd,
      );
      expect(
        engine.validateJamat(
          dhuhr,
          const JamatConfig(mode: JamatMode.fixed, fixedHour: 13, fixedMinute: 30),
        ),
        isNull,
      );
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

    test('duas.json parses cleanly with Arabic, EN, BN, transliterationBn, and salah_6 note', () {
      final raw = File('assets/data/duas.json').readAsStringSync();
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => DuaEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(list.length, greaterThanOrEqualTo(34));
      for (final d in list) {
        expect(d.arabic.isNotEmpty, isTrue);
        expect(d.meaningEn.isNotEmpty, isTrue);
        expect(d.meaningBn.isNotEmpty, isTrue);
        expect(d.transliterationBn.isNotEmpty, isTrue);
        expect(d.reference.isNotEmpty, isTrue);
      }
      final azanDua = list.firstWhere((d) => d.id == 'salah_6');
      expect(azanDua.noteEn?.isNotEmpty, isTrue);
      expect(azanDua.noteBn?.isNotEmpty, isTrue);
      expect(list.where((d) => d.category == 'health_daily').length, 10);
    });

    test('daily_ayahs.json and daily_dhikr.json parse cleanly with EN/BN content', () {
      final ayahsRaw = File('assets/data/daily_ayahs.json').readAsStringSync();
      final ayahs = (jsonDecode(ayahsRaw) as List<dynamic>)
          .map((e) => DailyAyah.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(ayahs.length, greaterThanOrEqualTo(30));
      for (final a in ayahs) {
        expect(a.arabic.isNotEmpty, isTrue);
        expect(a.meaningEn.isNotEmpty, isTrue);
        expect(a.meaningBn.isNotEmpty, isTrue);
        expect(a.transliterationBn.isNotEmpty, isTrue);
        expect(a.ayahRef.isNotEmpty, isTrue);
      }

      final dhikrRaw = File('assets/data/daily_dhikr.json').readAsStringSync();
      final dhikr = (jsonDecode(dhikrRaw) as List<dynamic>)
          .map((e) => DailyDhikr.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(dhikr.length, greaterThanOrEqualTo(30));
      for (final d in dhikr) {
        expect(d.arabic.isNotEmpty, isTrue);
        expect(d.meaningEn.isNotEmpty, isTrue);
        expect(d.meaningBn.isNotEmpty, isTrue);
        expect(d.transliterationBn.isNotEmpty, isTrue);
        expect(d.virtueEn.isNotEmpty, isTrue);
        expect(d.virtueBn.isNotEmpty, isTrue);
        expect(d.targetCount, greaterThan(0));
      }
    });

    test('asma_ul_husna.json contains 99 names and surahs.json contains Kahf/Yaseen/Mulk', () {
      final asmaRaw = File('assets/data/asma_ul_husna.json').readAsStringSync();
      final asma = (jsonDecode(asmaRaw) as List<dynamic>)
          .map((e) => AsmaEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(asma.length, 99);

      final surahsRaw = File('assets/data/surahs.json').readAsStringSync();
      final surahs = (jsonDecode(surahsRaw) as List<dynamic>)
          .map((e) => SurahEntry.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(surahs.length, 3);
      expect(surahs.map((s) => s.number).toList(), [18, 36, 67]);
      expect(surahs[0].ayahs.length, 110);
      expect(surahs[1].ayahs.length, 83);
      expect(surahs[2].ayahs.length, 30);
    });

    test('daily_hadith.json contains 30 authentic Hadiths with EN/BN content', () {
      final raw = File('assets/data/daily_hadith.json').readAsStringSync();
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => DailyHadith.fromJson(e as Map<String, dynamic>))
          .toList();
      expect(list.length, 30);
      for (final h in list) {
        expect(h.arabic.isNotEmpty, isTrue);
        expect(h.meaningEn.isNotEmpty, isTrue);
        expect(h.meaningBn.isNotEmpty, isTrue);
        expect(h.reference.isNotEmpty, isTrue);
      }
    });
  });

  group('Localization & Formatting', () {
    test('formats Bangla digits, Friday Jumu\'ah, and time ranges cleanly', () {
      final en = AppStrings.of(AppLanguage.en);
      final bn = AppStrings.of(AppLanguage.bn);
      expect(bn.formatDigits('05:23'), '০৫:২৩');
      expect(bn.formatTime(DateTime.utc(2026, 12, 25, 5, 12)), '৫:১২ পূর্বাহ্ণ');
      expect(bn.formatTime(DateTime.utc(2026, 12, 25, 15, 40)), '৩:৪০ অপরাহ্ণ');
      expect(bn.prayerName(PrayerType.fajr), 'ফজর');
      expect(bn.prayerName(PrayerType.dhuhr, isFriday: true), 'জুমআ');

      expect(
        en.formatTimeRange(
          DateTime.utc(2026, 12, 25, 6, 38),
          DateTime.utc(2026, 12, 25, 6, 53),
        ),
        '6:38–6:53 AM',
      );
      expect(
        en.formatTimeRange(
          DateTime.utc(2026, 12, 25, 11, 58),
          DateTime.utc(2026, 12, 25, 15, 43),
        ),
        '11:58 AM – 3:43 PM',
      );
    });
  });

  testWidgets(
      'Waqt boots cleanly at 360x800, toggles EN/BN, opens Waqt Details sheet, and switches tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

    // Tap Fajr row to open combined Waqt Details + Jam'at + Sound sheet
    await tester.tap(find.text('Fajr').first);
    await tester.pumpAndSettle();
    expect(find.text('Waqt Details'), findsOneWidget);
    expect(find.text('Set Local Jam\'at Time'), findsOneWidget);
    expect(find.text('Alert Sound'), findsOneWidget);
    expect(find.text('Short Azan'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Toggle to Bangla instantly
    await tester.tap(find.text('বাংলা'));
    await tester.pump();
    expect(find.text('ঢাকা'), findsOneWidget);
    expect(find.text('আজ'), findsOneWidget);
    expect(find.text('দোয়া'), findsOneWidget);
    expect(find.text('টুলস'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);

    // Switch back to English and verify Daily Aml card + Today's Reflection card
    await tester.tap(find.text('EN'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Start with Quran'), 300);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Today\'s Aml • 0/5'), findsOneWidget);
    expect(find.text('Small deeds, done consistently'), findsOneWidget);
    await tester.tap(find.text('Hadith'));
    await tester.pumpAndSettle();
    expect(find.text('Today\'s Hadith'), findsOneWidget);
    await tester.tap(find.text('Mark as Read'));
    await tester.pumpAndSettle();
    expect(find.text('Today\'s Aml • 1/5'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Daily Dhikr'), 300);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily Dhikr'));
    await tester.pumpAndSettle();
    expect(find.text('Count in Tasbih'), findsOneWidget);

    // Switch to Duas tab
    await tester.tap(find.text('Duas'));
    await tester.pump();
    expect(find.text('Translit'), findsOneWidget);

    // Switch to Tools tab and check new tools
    await tester.tap(find.text('Tools'));
    await tester.pump();
    expect(find.text('Qibla Compass'), findsOneWidget);
    expect(find.text('Tasbih'), findsOneWidget);
    expect(find.text('Essential Surahs'), findsOneWidget);
    expect(find.text('Quran Reading Goal'), findsOneWidget);
    expect(find.text('99 Names of Allah'), findsOneWidget);
    expect(find.textContaining('No account'), findsNothing);

    // Open Essential Surahs
    await tester.tap(find.text('Essential Surahs'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Quran Reading Goal
    await tester.tap(find.text('Quran Reading Goal'));
    await tester.pumpAndSettle();
    expect(find.text('Today\'s Progress'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open 99 Names of Allah
    await tester.tap(find.text('99 Names of Allah'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Scroll down in Tools to reach Ramadan, Salah, Monthly, Settings
    await tester.scrollUntilVisible(find.text('Ramadan & Fasting'), 300);
    await tester.tap(find.text('Ramadan & Fasting'));
    await tester.pumpAndSettle();
    expect(find.text('Days until Ramadan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Salah & Qaza screen
    await tester.scrollUntilVisible(find.text('Salah & Qaza'), 300);
    await tester.tap(find.text('Salah & Qaza'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days consistency'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Monthly Timetable screen
    await tester.scrollUntilVisible(find.text('Monthly Timetable'), 300);
    await tester.tap(find.text('Monthly Timetable'));
    await tester.pumpAndSettle();
    expect(find.text('Export'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Qibla and verify calibration guide & sensor status
    await tester.drag(find.byType(ListView).first, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qibla Compass'));
    await tester.pumpAndSettle();
    expect(find.text('Calibrate'), findsOneWidget);
    await tester.tap(find.text('Calibrate'));
    await tester.pumpAndSettle();
    expect(find.text('Compass Calibration Guide'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Settings'), 300);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Send Test Alert'), findsOneWidget);
    expect(find.text('Ongoing Waqt Notification'), findsOneWidget);
    expect(find.textContaining('AMOLED'), findsNothing);
    expect(find.textContaining('No account'), findsNothing);
    await tester.scrollUntilVisible(find.text('Home Widget Theme'), 300);
    expect(find.text('Home Widget Theme'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mohammad Shah Alam'), 300);
    expect(find.text('Mohammad Shah Alam'), findsOneWidget);
  });

  test('AppState tracks per-prayer sound, fasting log, Salah/Qaza, Jumuah, Quran goal, and widget theme', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init(startTicker: false, loadAssets: false);

    final day = DateTime.utc(2026, 12, 25);
    await state.setPrayerSoundMode(PrayerType.fajr, NotificationSoundMode.shortAzan);
    await state.setPrayerSoundMode(PrayerType.dhuhr, NotificationSoundMode.silent);
    expect(state.soundModeFor(PrayerType.fajr), NotificationSoundMode.shortAzan);
    expect(state.soundModeFor(PrayerType.dhuhr), NotificationSoundMode.silent);

    await state.setWidgetTheme(WidgetThemeMode.dark);
    expect(state.widgetTheme, WidgetThemeMode.dark);

    await state.toggleFasting(day);
    expect(state.isFastingOn(day), isTrue);
    expect(state.fastedCountForDates([day]), 1);

    await state.setSalahStatus(day, PrayerType.fajr, SalahStatus.jamat);
    await state.setSalahStatus(day, PrayerType.asr, SalahStatus.missed);
    expect(state.qazaCount(PrayerType.asr), 1);
    final summary = state.weeklySalahSummary(day);
    expect(summary.offered, 1);
    expect(summary.jamat, 1);

    await state.setSalahStatus(day, PrayerType.asr, SalahStatus.offered);
    expect(state.qazaCount(PrayerType.asr), 0);

    await state.toggleJumuahItem(day, 'kahf');
    expect(state.isJumuahItemDone(day, 'kahf'), isTrue);
    expect(state.jumuahDoneCount(day, ['ghusl', 'kahf']), 1);

    await state.addQuranPages(4);
    expect(state.quranPagesRead, 4);
    expect(state.currentQuranJuz, 1);
    await state.setQuranDailyGoal(10);
    expect(state.quranDailyGoal, 10);
    await state.resetQuranProgress();
    expect(state.quranPagesRead, 0);

    // Daily Aml 5-circle tracker
    await state.setAmlTarget(AmlCategory.quran, 5);
    expect(state.nextIncompleteAml(state.schedule.date), AmlCategory.quran);
    await state.incrementAml(AmlCategory.quran, delta: 5);
    expect(state.amlDoneCount(state.schedule.date), 1);
    expect(state.nextIncompleteAml(state.schedule.date), AmlCategory.hadith);
    await state.incrementAml(AmlCategory.hadith);
    expect(state.amlDoneCount(state.schedule.date), 2);
    expect(state.amlStreak(state.schedule.date), 1);
    await state.setAmlTarget(AmlCategory.zikr, 33);
    await state.incrementAml(AmlCategory.zikr, delta: 33);
    expect(state.amlDoneCount(state.schedule.date), 3);
    await state.resetTodayAml();
    expect(state.amlDoneCount(state.schedule.date), 0);
  });

  testWidgets('TasbihScreen isolates Aml mode phrases, targets, and counters',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init(startTicker: false, loadAssets: false);

    // Durood Aml mode
    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: state,
          builder: (_, _) => TasbihScreen(
            key: const ValueKey('durood'),
            state: state,
            amlCategory: AmlCategory.durood,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Durood Sharif'), findsOneWidget);
    expect(find.text('SubhanAllah'), findsNothing);
    expect(find.text('Astaghfirullah'), findsNothing);
    expect(find.text('Free'), findsNothing);
    expect(find.text("Today's Durood"), findsOneWidget);

    await tester.tap(find.text('0'));
    await tester.pump();

    expect(state.amlCount(state.schedule.date, AmlCategory.durood), 1);
    expect(state.tasbihCount, 0);
    expect(state.tasbihTotal, 0);

    // Reset requires confirmation
    await tester.tap(find.byTooltip('Reset'));
    await tester.pumpAndSettle();
    expect(find.text("Reset today's Durood count to zero?"), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(state.amlCount(state.schedule.date, AmlCategory.durood), 1);

    await tester.tap(find.byTooltip('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(state.amlCount(state.schedule.date, AmlCategory.durood), 0);

    // Zikr Aml mode only shows Zikr phrases
    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: state,
          builder: (_, _) => TasbihScreen(
            key: const ValueKey('zikr'),
            state: state,
            amlCategory: AmlCategory.zikr,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SubhanAllah'), findsOneWidget);
    expect(find.text('Alhamdulillah'), findsOneWidget);
    expect(find.text('Durood Sharif'), findsNothing);
    expect(find.text('Astaghfirullah'), findsNothing);
    expect(find.text('Free'), findsNothing);

    // Standalone Tasbih mode keeps Free & Lifetime total
    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: state,
          builder: (_, _) => TasbihScreen(
            key: const ValueKey('standalone'),
            state: state,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Free'), findsOneWidget);
    expect(find.text('Lifetime total: 0'), findsOneWidget);
  });
}
