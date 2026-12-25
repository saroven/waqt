import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

class RamadanScreen extends StatelessWidget {
  final AppState state;

  const RamadanScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    final locNow = state.currentLocationNow;
    final todayDate = DateTime.utc(locNow.year, locNow.month, locNow.day);
    final hNow = HijriCalendar.fromDate(
      todayDate.add(Duration(days: state.hijriOffsetDays)),
    );

    final int targetYear =
        hNow.hMonth > 9 ? hNow.hYear + 1 : hNow.hYear;
    final bool inRamadan = hNow.hMonth == 9;
    final ramadanStartBase = HijriCalendar().hijriToGregorian(targetYear, 9, 1);
    final ramadanStart = DateTime.utc(
      ramadanStartBase.year,
      ramadanStartBase.month,
      ramadanStartBase.day,
    ).subtract(Duration(days: state.hijriOffsetDays));
    final daysInRamadan = HijriCalendar().getDaysInMonth(targetYear, 9);
    final daysUntil = ramadanStart.difference(todayDate).inDays;

    final dates = List.generate(
      daysInRamadan,
      (i) => ramadanStart.add(Duration(days: i)),
      growable: false,
    );
    final fastedCount = state.fastedCountForDates(dates);

    return Scaffold(
      appBar: AppBar(title: Text(s.ramadanTracker)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF0E2B24), Color(0xFF071511)]
                    : const [Color(0xFF0E5A4C), Color(0xFF0A3F35)],
              ),
              border: isDark
                  ? Border.all(color: const Color(0xFF1D443A))
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inRamadan
                      ? '${s.ramadanDayLabel} ${s.formatDigits('${hNow.hDay}')} / ${s.formatDigits('$daysInRamadan')}'
                      : s.daysToRamadan,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      inRamadan
                          ? s.formatDigits('${hNow.hDay}')
                          : s.formatDigits('${daysUntil < 0 ? 0 : daysUntil}'),
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        inRamadan
                            ? s.formatHijri(hNow.hDay, 9, targetYear)
                            : '${s.days} • ${s.formatDigits('$targetYear')}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(color: Colors.white.withValues(alpha: 0.14), height: 1),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${s.fastedLabel}: ${s.formatDigits('$fastedCount')} / ${s.formatDigits('$daysInRamadan')}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF3CF87),
                      ),
                    ),
                    Text(
                      state.location.displayName(s.isBn),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 34,
                        child: Text(
                          s.dayCol,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          s.dateCol,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 72,
                        child: Text(
                          s.sehriEnds,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 72,
                        child: Text(
                          s.iftar,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                const Divider(),
                for (var i = 0; i < dates.length; i++) ...[
                  if (i > 0) const Divider(),
                  _RamadanRow(
                    dayNumber: i + 1,
                    date: dates[i],
                    isToday: dates[i].year == todayDate.year &&
                        dates[i].month == todayDate.month &&
                        dates[i].day == todayDate.day,
                    state: state,
                    primary: primary,
                    gold: gold,
                    muted: muted,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RamadanRow extends StatelessWidget {
  final int dayNumber;
  final DateTime date;
  final bool isToday;
  final AppState state;
  final Color primary;
  final Color gold;
  final Color muted;

  const _RamadanRow({
    required this.dayNumber,
    required this.date,
    required this.isToday,
    required this.state,
    required this.primary,
    required this.gold,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final sch = state.engine.computeSchedule(
      location: state.location,
      now: DateTime.utc(date.year, date.month, date.day, 12),
      method: state.calcMethod,
      madhab: state.madhab,
      hijriOffsetDays: state.hijriOffsetDays,
      jamatConfigs: state.jamatConfigs,
      fridayJumuahConfig: state.fridayJumuahConfig,
      reminderToggles: state.reminderToggles,
    );
    final fasted = state.isFastingOn(date);

    return Container(
      color: isToday ? primary.withValues(alpha: 0.08) : Colors.transparent,
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              s.formatDigits('$dayNumber'),
              style: TextStyle(
                fontSize: 13,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                color: isToday ? primary : null,
              ),
            ),
          ),
          Expanded(
            child: Text(
              s.formatGregorian(date),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: isToday ? primary : muted,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              s.formatTimeShort(sch.sehriEnds),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          SizedBox(
            width: 72,
            child: Text(
              s.formatTimeShort(sch.iftar),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: gold,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              tooltip: s.fastedLabel,
              onPressed: () {
                HapticFeedback.selectionClick();
                state.toggleFasting(date);
              },
              icon: Icon(
                fasted
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: fasted ? primary : muted.withValues(alpha: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
