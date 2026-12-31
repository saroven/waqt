import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/state/app_state.dart';
import 'screens/asma_screen.dart';
import 'screens/hijri_calendar_screen.dart';
import 'screens/monthly_timetable_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/quran_goal_screen.dart';
import 'screens/ramadan_screen.dart';
import 'screens/salah_tracker_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/surah_reader_screen.dart';
import 'screens/tasbih_screen.dart';
import 'screens/zakat_screen.dart';

enum ToolGroup { quick, read, worship, plan, app }

/// One entry per tool, shared by the Tools tab and global search.
class ToolEntry {
  final ToolGroup group;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool gold;
  final Widget Function(AppState state) screen;

  const ToolEntry({
    required this.group,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.gold = false,
    required this.screen,
  });

  void open(BuildContext context, AppState state) => pushScreen(
        context,
        state,
        () => screen(state),
      );
}

/// Pushes a screen that rebuilds whenever [state] changes.
Future<void> pushScreen(
  BuildContext context,
  AppState state,
  Widget Function() builder,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ListenableBuilder(
        listenable: state,
        builder: (_, _) => builder(),
      ),
    ),
  );
}

List<ToolEntry> buildTools(AppStrings s) => [
      ToolEntry(
        group: ToolGroup.quick,
        icon: Icons.explore_rounded,
        title: s.qiblaCompass,
        subtitle: s.qiblaBearing,
        screen: (st) => QiblaScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.quick,
        icon: Icons.touch_app_rounded,
        title: s.tasbihCounter,
        subtitle: s.lifetimeTotal,
        gold: true,
        screen: (st) => TasbihScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.read,
        icon: Icons.menu_book_rounded,
        title: s.surahReader,
        subtitle: s.surahReaderSub,
        screen: (st) => SurahReaderScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.read,
        icon: Icons.flag_outlined,
        title: s.quranGoalTitle,
        subtitle: s.quranGoalSub,
        gold: true,
        screen: (st) => QuranGoalScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.read,
        icon: Icons.auto_awesome_rounded,
        title: s.asmaTitle,
        subtitle: s.asmaSub,
        screen: (st) => AsmaScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.worship,
        icon: Icons.nightlight_round,
        title: s.ramadanTracker,
        subtitle: s.ramadanTrackerSub,
        screen: (st) => RamadanScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.worship,
        icon: Icons.fact_check_outlined,
        title: s.salahTracker,
        subtitle: s.salahTrackerSub,
        gold: true,
        screen: (st) => SalahTrackerScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.plan,
        icon: Icons.calendar_month_rounded,
        title: s.monthlyTimetable,
        subtitle: s.monthlyTimetableSub,
        screen: (st) => MonthlyTimetableScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.plan,
        icon: Icons.event_rounded,
        title: s.hijriCalendar,
        subtitle: s.hijriCalendarSub,
        screen: (st) => HijriCalendarScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.plan,
        icon: Icons.volunteer_activism_rounded,
        title: s.zakatTitle,
        subtitle: s.zakatSub,
        gold: true,
        screen: (st) => ZakatScreen(state: st),
      ),
      ToolEntry(
        group: ToolGroup.app,
        icon: Icons.tune_rounded,
        title: s.settings,
        subtitle: s.settingsSubtitle,
        screen: (st) => SettingsScreen(state: st),
      ),
    ];
