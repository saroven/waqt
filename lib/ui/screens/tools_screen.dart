import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import 'asma_screen.dart';
import 'monthly_timetable_screen.dart';
import 'qibla_screen.dart';
import 'quran_goal_screen.dart';
import 'ramadan_screen.dart';
import 'salah_tracker_screen.dart';
import 'settings_screen.dart';
import 'surah_reader_screen.dart';
import 'tasbih_screen.dart';

class ToolsScreen extends StatelessWidget {
  final AppState state;

  const ToolsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Text(
              s.tabTools,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _QuickToolCard(
                  icon: Icons.explore_rounded,
                  accent: primary,
                  title: s.qiblaCompass,
                  value:
                      '${s.formatDigits(state.schedule.qiblaBearing.toStringAsFixed(1))}°',
                  muted: muted,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => QiblaScreen(state: state),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickToolCard(
                  icon: Icons.touch_app_rounded,
                  accent: gold,
                  title: s.tasbihCounter,
                  value: s.formatDigits('${state.tasbihCount}'),
                  muted: muted,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ListenableBuilder(
                        listenable: state,
                        builder: (_, _) => TasbihScreen(state: state),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.menu_book_rounded, color: primary, size: 20),
                  ),
                  title: Text(
                    s.surahReader,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  subtitle: Text(
                    s.surahReaderSub,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SurahReaderScreen(state: state),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.flag_outlined, color: gold, size: 20),
                  ),
                  title: Text(
                    s.quranGoalTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  subtitle: Text(
                    s.quranGoalSub,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ListenableBuilder(
                        listenable: state,
                        builder: (_, _) => QuranGoalScreen(state: state),
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.auto_awesome_rounded, color: primary, size: 20),
                  ),
                  title: Text(
                    s.asmaTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  subtitle: Text(
                    s.asmaSub,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AsmaScreen(state: state),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.nightlight_round, color: primary, size: 20),
                  ),
                  title: Text(
                    s.ramadanTracker,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  subtitle: Text(
                    s.ramadanTrackerSub,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ListenableBuilder(
                        listenable: state,
                        builder: (_, _) => RamadanScreen(state: state),
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.fact_check_outlined, color: gold, size: 20),
                  ),
                  title: Text(
                    s.salahTracker,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  subtitle: Text(
                    s.salahTrackerSub,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ListenableBuilder(
                        listenable: state,
                        builder: (_, _) => SalahTrackerScreen(state: state),
                      ),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(Icons.calendar_month_rounded, color: primary, size: 20),
                  ),
                  title: Text(
                    s.monthlyTimetable,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  subtitle: Text(
                    s.monthlyTimetableSub,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MonthlyTimetableScreen(state: state),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.tune_rounded, color: primary, size: 20),
                  ),
                  title: Text(
                    s.settings,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    s.settingsSubtitle,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: muted),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(state: state),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: Icon(
                    state.hasNotificationPermission
                        ? Icons.notifications_active_outlined
                        : Icons.notifications_off_outlined,
                    color: state.hasNotificationPermission ? primary : gold,
                  ),
                  title: Text(
                    s.scheduledAlertsCount(state.scheduledNotificationsCount),
                    style: const TextStyle(fontSize: 13.5),
                  ),
                  subtitle: Text(
                    state.canScheduleExactAlarms
                        ? s.exactAlarmsActive
                        : s.exactAlarmsInexact,
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickToolCard extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String value;
  final Color muted;
  final VoidCallback onTap;

  const _QuickToolCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.value,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: accent, size: 20),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
