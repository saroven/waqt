import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqt/core/calendar/islamic_events.dart';
import 'package:waqt/core/insights/salah_insights.dart';
import 'package:waqt/core/l10n/app_strings.dart';
import 'package:waqt/core/models/prayer_schedule.dart';
import 'package:waqt/core/state/app_state.dart';
import 'package:waqt/core/zakat/zakat_calculator.dart';
import 'package:waqt/ui/screens/search_screen.dart';
import 'package:waqt/ui/screens/surah_reader_screen.dart';
import 'package:waqt/ui/screens/zakat_screen.dart';
import 'package:waqt/ui/theme/waqt_theme.dart';
import 'package:waqt/ui/widgets/glass.dart';
import 'package:waqt/ui/widgets/quick_salah_log.dart';

void main() {
  group('SalahInsights', () {
    final today = DateTime.utc(2026, 12, 31);
    SalahInsights compute(
      Map<int, Map<PrayerType, SalahStatus>> byDaysAgo,
    ) =>
        SalahInsights.compute(
          today: today,
          statusOf: (d, p) =>
              byDaysAgo[today.difference(d).inDays]?[p] ?? SalahStatus.none,
        );
    Map<PrayerType, SalahStatus> all(SalahStatus s) =>
        {for (final p in PrayerType.values) p: s};

    test('an empty log has no rates and no streak', () {
      final i = compute({});
      expect(i.isEmpty, isTrue);
      expect(i.completionRate, 0);
      expect(i.jamatRate, 0);
      expect(i.currentStreak, 0);
      expect(i.days.length, 35);
      expect(i.days.last.date, today);
    });

    test('an unfinished today does not break the streak', () {
      final i = compute({
        0: {PrayerType.fajr: SalahStatus.offered},
        1: all(SalahStatus.offered),
        2: all(SalahStatus.jamat),
      });
      expect(i.currentStreak, 2);
    });

    test('a completed today counts, and a gap ends the streak', () {
      final i = compute({
        0: all(SalahStatus.offered),
        2: all(SalahStatus.offered),
        3: all(SalahStatus.offered),
        4: all(SalahStatus.offered),
      });
      expect(i.currentStreak, 1);
      expect(i.bestStreak, 3);
    });

    test('rates ignore days before tracking and prayers not logged today', () {
      final i = compute({
        0: {PrayerType.fajr: SalahStatus.jamat},
        1: {...all(SalahStatus.offered), PrayerType.asr: SalahStatus.missed},
      });
      expect(i.possible, 6);
      expect(i.prayed, 5);
      expect(i.missed, 1);
      expect(i.jamatRate, closeTo(0.2, 1e-9));
      expect(i.rateByPrayer[PrayerType.asr], 0);
      expect(i.rateByPrayer[PrayerType.fajr], 1);
    });
  });

  group('Zakat', () {
    test('is 2.5% of net assets at or above Nisab, and nothing below', () {
      final z = const ZakatInputs(unit: MetalUnit.gram)
          .withValue(ZakatField.silverPrice, 100) // Nisab 61,236
          .withValue(ZakatField.cash, 80000)
          .withValue(ZakatField.debts, 10000);
      expect(z.nisab, closeTo(61236, 0.01));
      expect(z.netAssets, 70000);
      expect(z.zakatDue, closeTo(1750, 0.01));
      expect(z.withValue(ZakatField.debts, 20000).zakatDue, 0);
    });

    test('is not claimed until the Nisab price is known', () {
      final z = const ZakatInputs().withValue(ZakatField.cash, 1e7);
      expect(z.nisab, isNull);
      expect(z.isDue, isFalse);
    });

    test('switching units keeps every amount the same', () {
      final bhori = const ZakatInputs()
          .withBasis(NisabBasis.gold)
          .withValue(ZakatField.goldWeight, 10)
          .withValue(ZakatField.goldPrice, 200000);
      expect(bhori.nisab, closeTo(1500000, 0.01)); // 7.5 bhori
      final gram = bhori.withUnit(MetalUnit.gram);
      expect(gram[ZakatField.goldWeight], closeTo(116.64, 1e-6));
      expect(gram.goldValue, closeTo(bhori.goldValue, 1e-3));
      expect(gram.nisab, closeTo(bhori.nisab!, 1e-3));
    });

    test('flags metal without a price, and reads Bangla digits', () {
      expect(
        const ZakatInputs().withValue(ZakatField.goldWeight, 1).missingPrice,
        isTrue,
      );
      expect(ZakatInputs.parse('১২,৩৪৫.৫'), 12345.5);
      expect(ZakatInputs.parse('abc'), 0);
      expect(ZakatInputs.parse('-5'), 0);
    });

    test('survives encoding, and tolerates damaged data', () {
      final z = const ZakatInputs(unit: MetalUnit.gram)
          .withValue(ZakatField.cash, 5);
      expect(ZakatInputs.decode(z.encode())[ZakatField.cash], 5);
      expect(ZakatInputs.decode(z.encode()).unit, MetalUnit.gram);
      expect(ZakatInputs.decode('{bad').values, isEmpty);
    });

    test('groups money the local way', () {
      expect(AppStrings.of(AppLanguage.en).formatMoney(1234567), '1,234,567');
      expect(AppStrings.of(AppLanguage.bn).formatMoney(1234567), '১২,৩৪,৫৬৭');
      expect(AppStrings.of(AppLanguage.en).formatMoney(999), '999');
    });
  });

  group('HijriMath', () {
    test('round-trips dates for every offset', () {
      for (var offset = -2; offset <= 2; offset++) {
        final m = HijriMath(offset);
        final h = m.fromGregorian(DateTime.utc(2026, 12, 31));
        expect(
          m.toGregorian(h.hYear, h.hMonth, h.hDay),
          DateTime.utc(2026, 12, 31),
        );
      }
    });

    test('lists each event once, in order, never in the past', () {
      final today = DateTime.utc(2026, 12, 31);
      final list = const HijriMath(0).upcoming(today);
      expect(list.length, IslamicEvent.all.length);
      for (var i = 0; i < list.length; i++) {
        expect(list[i].daysAway, inInclusiveRange(0, 355));
        if (i > 0) expect(list[i].date.isBefore(list[i - 1].date), isFalse);
      }
      // 1 Ramadan 1448 falls in February 2027.
      final ramadan = list.firstWhere((e) => e.event.month == 9);
      expect((ramadan.date.year, ramadan.date.month), (2027, 2));
    });

    test('white days exclude Ramadan and 13 Dhu al-Hijjah', () {
      expect(HijriMath.isWhiteDay(7, 13), isTrue);
      expect(HijriMath.isWhiteDay(7, 16), isFalse);
      expect(HijriMath.isWhiteDay(9, 14), isFalse);
      expect(HijriMath.isWhiteDay(12, 13), isFalse);
      expect(HijriMath.isWhiteDay(12, 14), isTrue);
    });
  });

  group('Backup', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    Future<AppState> fresh([Map<String, Object> prefs = const {}]) async {
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(prefs);
      final s = AppState();
      await s.init(startTicker: false, loadAssets: false);
      return s;
    }

    test('restores on another device, replacing what was there', () async {
      final day = DateTime.utc(2026, 12, 25);
      final a = await fresh();
      await a.setLanguage(AppLanguage.bn);
      await a.setAccent(AccentPalette.amethyst);
      await a.setGlassEffects(false);
      await a.setSalahStatus(day, PrayerType.fajr, SalahStatus.jamat);
      await a.toggleAyahBookmark(18, 10);
      await a.setLastReadAyah(18, 42);
      await a.setDuaArabicSize(26);
      final text = a.exportBackup();

      final b = await fresh();
      await b.setSalahStatus(day, PrayerType.isha, SalahStatus.offered);
      await b.toggleFasting(day);
      await b.setAmlTarget(AmlCategory.zikr, 500);
      expect(await b.importBackup(text), isTrue);

      expect(b.language, AppLanguage.bn);
      expect(b.accent, AccentPalette.amethyst);
      expect(b.glassEffects, isFalse);
      expect(b.salahStatus(day, PrayerType.fajr), SalahStatus.jamat);
      expect(b.ayahBookmarks, [(surah: 18, ayah: 10)]);
      expect(b.lastReadAyah(18), 42);
      expect(b.duaArabicSize, 26);
      // Data that was only on the second device is gone.
      expect(b.salahStatus(day, PrayerType.isha), SalahStatus.none);
      expect(b.isFastingOn(day), isFalse);
      expect(b.amlTarget(AmlCategory.zikr), 33);
    });

    test('rejects bad input without touching existing data', () async {
      final s = await fresh();
      await s.setAccent(AccentPalette.sapphire);
      for (final bad in [
        '',
        'hello',
        '[]',
        '{"app":"other","schema":1,"data":{}}',
        '{"app":"waqt","schema":99,"data":{}}',
        // A wrong type here would crash every later launch.
        '{"app":"waqt","schema":1,"data":{"accent":"blue"}}',
        '{"app":"waqt","schema":1,"data":{"fav_duas":[1,2]}}',
      ]) {
        expect(await s.importBackup(bad), isFalse, reason: bad);
      }
      expect(s.accent, AccentPalette.sapphire);
    });

    test('leaves out device-only flags', () async {
      final s = await fresh({'asked_notif_perm': true, 'accent': 1});
      final data = (jsonDecode(s.exportBackup()) as Map)['data'] as Map;
      expect(data.containsKey('asked_notif_perm'), isFalse);
      expect(data['accent'], 1);
    });
  });

  group('New screens', () {
    Future<AppState> pump(
      WidgetTester tester,
      Widget Function(AppState) child, {
      Map<String, Object> prefs = const {},
    }) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.resetStatic();
      SharedPreferences.setMockInitialValues(prefs);
      final state = AppState();
      await tester.runAsync(() => state.init(startTicker: false));
      await tester.pumpWidget(
        MaterialApp(
          home: ListenableBuilder(
            listenable: state,
            builder: (_, _) => child(state),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return state;
    }

    testWidgets('quick log cycles a due prayer and refuses a future one',
        (tester) async {
      final state = await pump(
        tester,
        (s) => Scaffold(body: QuickSalahLog(state: s)),
      );
      final sch = state.schedule;
      for (final p in sch.prayers) {
        final due = !state.currentLocationNow.isBefore(p.startTime);
        final cell = find.byType(InkWell).at(p.type.index);
        SalahStatus status() => state.salahStatus(sch.date, p.type);
        await tester.tap(cell);
        await tester.pumpAndSettle();
        expect(status(), due ? SalahStatus.offered : SalahStatus.none);
        if (!due) continue;
        await tester.tap(cell);
        await tester.pumpAndSettle();
        expect(status(), SalahStatus.jamat);
        await tester.tap(cell);
        await tester.pumpAndSettle();
        expect(status(), SalahStatus.none);
      }
      // Logging here must never add to the missed-prayer count.
      expect(state.totalQazaCount, 0);
    });

    testWidgets('search finds an ayah and opens the surah there',
        (tester) async {
      await pump(tester, (s) => SearchScreen(state: s));
      await tester.enterText(find.byType(TextField), 'kahf 18:110');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Al-Kahf 18:110'));
      await tester.pumpAndSettle();
      expect(find.byType(SurahDetailScreen), findsOneWidget);
      expect(find.text('110'), findsOneWidget);
      expect(find.text('1'), findsNothing);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('No results found'), findsOneWidget);
    });

    testWidgets('surah list resumes at the last-read ayah', (tester) async {
      await pump(
        tester,
        (s) => SurahReaderScreen(state: s),
        prefs: {'surah_last_18': 42},
      );
      await tester.tap(find.text('Continue from ayah 42'));
      await tester.pumpAndSettle();
      expect(find.text('42'), findsOneWidget);
      // Earlier ayahs are still reachable by scrolling up.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(find.text('41'), findsOneWidget);
    });

    testWidgets('zakat screen calculates as you type', (tester) async {
      final state = await pump(tester, (s) => ZakatScreen(state: s));
      await tester.scrollUntilVisible(
        find.widgetWithText(TextField, 'Cash & bank'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Cash & bank'),
        '1000000',
      );
      await state.setZakatInputs(
        state.zakatInputs.withValue(ZakatField.silverPrice, 2000),
      );
      await tester.pumpAndSettle();
      expect(state.zakatInputs.zakatDue, 25000);
      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await tester.pumpAndSettle();
      expect(find.text('25,000'), findsOneWidget);
    });

    testWidgets('glass off removes every backdrop filter', (tester) async {
      for (final on in [true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: WaqtTheme.light(effects: on),
            home: const Scaffold(
              body: GlassCard(blur: true, child: Text('x')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byType(BackdropFilter),
          on ? findsOneWidget : findsNothing,
        );
      }
    });
  });
}
