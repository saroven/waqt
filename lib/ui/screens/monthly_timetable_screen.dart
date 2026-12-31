import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/glass.dart';

class MonthlyTimetableScreen extends StatefulWidget {
  final AppState state;

  const MonthlyTimetableScreen({super.key, required this.state});

  @override
  State<MonthlyTimetableScreen> createState() => _MonthlyTimetableScreenState();
}

class _MonthlyTimetableScreenState extends State<MonthlyTimetableScreen> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final now = widget.state.currentLocationNow;
    _year = now.year;
    _month = now.month;
  }

  void _shiftMonth(int delta) {
    setState(() {
      var m = _month + delta;
      var y = _year;
      if (m < 1) {
        m = 12;
        y--;
      } else if (m > 12) {
        m = 1;
        y++;
      }
      _year = y;
      _month = m;
    });
  }

  int get _daysInMonth => DateTime(_year, _month + 1, 0).day;

  String _monthTitle(bool isBn) {
    const en = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const bn = [
      'জানুয়ারি', 'ফেব্রুয়ারি', 'মার্চ', 'এপ্রিল', 'মে', 'জুন',
      'জুলাই', 'আগস্ট', 'সেপ্টেম্বর', 'অক্টোবর', 'নভেম্বর', 'ডিসেম্বর',
    ];
    final mName = isBn ? bn[_month - 1] : en[_month - 1];
    return '$mName ${widget.state.s.formatDigits('$_year')}';
  }

  void _exportCsv(List<DailyPrayerSchedule> schedules) {
    final s = widget.state.s;
    final loc = widget.state.location.name;
    final buf = StringBuffer()
      ..writeln('Waqt Monthly Timetable — $loc (${_monthTitle(false)})')
      ..writeln('Date,Fajr/Sehri,Sunrise,Dhuhr,Asr,Maghrib/Iftar,Isha');
    String fmtCsv(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    for (final sch in schedules) {
      final d = sch.date;
      final dateStr =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final fajr = fmtCsv(sch.prayers[0].startTime);
      final sunrise = fmtCsv(sch.sunrise);
      final dhuhr = fmtCsv(sch.prayers[1].startTime);
      final asr = fmtCsv(sch.prayers[2].startTime);
      final maghrib = fmtCsv(sch.prayers[3].startTime);
      final isha = fmtCsv(sch.prayers[4].startTime);
      buf.writeln('$dateStr,$fajr,$sunrise,$dhuhr,$asr,$maghrib,$isha');
    }
    Clipboard.setData(ClipboardData(text: buf.toString()));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s.exportedCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final today = widget.state.currentLocationNow;

    final schedules = List.generate(_daysInMonth, (i) {
      return widget.state.engine.computeSchedule(
        location: widget.state.location,
        now: DateTime.utc(_year, _month, i + 1, 12),
        method: widget.state.calcMethod,
        madhab: widget.state.madhab,
        hijriOffsetDays: widget.state.hijriOffsetDays,
        jamatConfigs: widget.state.jamatConfigs,
        fridayJumuahConfig: widget.state.fridayJumuahConfig,
        reminderToggles: widget.state.reminderToggles,
      );
    }, growable: false);

    return Scaffold(
      appBar: GlassAppBar(
        title: Text(s.monthlyTimetable),
        actions: [
          TextButton.icon(
            onPressed: () => _exportCsv(schedules),
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(
              s.exportCsv,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Column(
                      children: [
                        Text(
                          _monthTitle(s.isBn),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          widget.state.location.displayName(s.isBn),
                          style: TextStyle(fontSize: 11.5, color: muted),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              child: GlassCard(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 16,
                    headingRowHeight: 40,
                    dataRowMinHeight: 36,
                    dataRowMaxHeight: 40,
                    columns: [
                      DataColumn(label: Text(s.dayCol)),
                      DataColumn(label: Text(s.prayerName(PrayerType.fajr))),
                      DataColumn(label: Text(s.sunrise)),
                      DataColumn(label: Text(s.prayerName(PrayerType.dhuhr))),
                      DataColumn(label: Text(s.prayerName(PrayerType.asr))),
                      DataColumn(label: Text(s.prayerName(PrayerType.maghrib))),
                      DataColumn(label: Text(s.prayerName(PrayerType.isha))),
                    ],
                    rows: List.generate(schedules.length, (i) {
                      final sch = schedules[i];
                      final isToday = today.year == _year &&
                          today.month == _month &&
                          today.day == i + 1;
                      final rowStyle = TextStyle(
                        fontSize: 12,
                        fontWeight:
                            isToday ? FontWeight.w800 : FontWeight.w500,
                        color: isToday ? primary : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      );
                      return DataRow(
                        color: isToday
                            ? WidgetStatePropertyAll(
                                primary.withValues(alpha: 0.1),
                              )
                            : null,
                        cells: [
                          DataCell(Text(s.formatDigits('${i + 1}'), style: rowStyle)),
                          DataCell(Text(s.formatTimeShort(sch.prayers[0].startTime), style: rowStyle)),
                          DataCell(Text(s.formatTimeShort(sch.sunrise), style: rowStyle)),
                          DataCell(Text(s.formatTimeShort(sch.prayers[1].startTime), style: rowStyle)),
                          DataCell(Text(s.formatTimeShort(sch.prayers[2].startTime), style: rowStyle)),
                          DataCell(Text(s.formatTimeShort(sch.prayers[3].startTime), style: rowStyle)),
                          DataCell(Text(s.formatTimeShort(sch.prayers[4].startTime), style: rowStyle)),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
