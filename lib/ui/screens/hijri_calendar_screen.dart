import 'package:material_ui/material_ui.dart';

import '../../core/calendar/islamic_events.dart';
import '../../core/state/app_state.dart';
import '../widgets/glass.dart';

class HijriCalendarScreen extends StatefulWidget {
  final AppState state;

  const HijriCalendarScreen({super.key, required this.state});

  @override
  State<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends State<HijriCalendarScreen> {
  /// Months relative to the current Hijri month.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final math = widget.state.hijriMath;
    final now = widget.state.currentLocationNow;
    final today = DateTime.utc(now.year, now.month, now.day);
    final hToday = math.fromGregorian(today);

    final index = hToday.hYear * 12 + (hToday.hMonth - 1) + _offset;
    final year = index ~/ 12;
    final month = index % 12 + 1;
    final first = math.toGregorian(year, month, 1);
    final count = math.daysInMonth(year, month);
    final last = first.add(Duration(days: count - 1));
    final lead = first.weekday % 7; // Sunday first
    final events = {
      for (final e in IslamicEvent.all)
        if (e.month == month) e.day: e,
    };

    Widget cell(int slot) {
      final day = slot - lead + 1;
      if (day < 1 || day > count) return const SizedBox(height: 50);
      final date = first.add(Duration(days: day - 1));
      final isToday = date == today;
      final event = events[day];
      final white = HijriMath.isWhiteDay(month, day);
      final fg = isToday
          ? scheme.onPrimary
          : event != null
              ? scheme.secondary
              : null;
      return Semantics(
        label: [
          s.formatHijri(day, month, year),
          s.formatGregorian(date),
          if (event != null) event.name(s.isBn),
          if (white) s.whiteDays,
        ].join(', '),
        excludeSemantics: true,
        child: Container(
          height: 50,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            color: isToday
                ? scheme.primary
                : event != null
                    ? scheme.secondary.withValues(alpha: 0.18)
                    : white
                        ? scheme.primary.withValues(alpha: 0.13)
                        : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                s.formatDigits('$day'),
                style: TextStyle(
                  fontSize: 15,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              Text(
                s.formatDigits('${date.day}'),
                style: TextStyle(
                  fontSize: 10,
                  height: 1.2,
                  color: isToday ? scheme.onPrimary : muted,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final weeks = ((lead + count) / 7).ceil();
    final range = '${s.formatGregorian(first)} – ${s.formatGregorian(last)}';

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlassAppBar(title: Text(s.hijriCalendar)),
      body: ListView(
        padding: pagePadding(context),
        children: [
          GlassCard(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip:
                          MaterialLocalizations.of(context).previousMonthTooltip,
                      onPressed: _offset > -24
                          ? () => setState(() => _offset--)
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => setState(() => _offset = 0),
                        child: Column(
                          children: [
                            Text(
                              s.hijriMonthYear(month, year),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              range,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
                      onPressed:
                          _offset < 24 ? () => setState(() => _offset++) : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final d in s.weekdayInitials)
                      Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: muted,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                for (var w = 0; w < weeks; w++)
                  Row(
                    children: [
                      for (var d = 0; d < 7; d++)
                        Expanded(child: cell(w * 7 + d)),
                    ],
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    _Legend(color: scheme.secondary, label: s.specialDay),
                    _Legend(color: scheme.primary, label: s.whiteDays),
                  ],
                ),
              ],
            ),
          ),
          SectionLabel(s.upcomingEvents),
          GlassCard(
            child: Column(
              children: [
                for (final (i, e) in math.upcoming(today).indexed) ...[
                  if (i > 0) const Divider(indent: 68),
                  ListTile(
                    leading: IconBadge(
                      icon: Icons.event_available_rounded,
                      color: i == 0 ? scheme.secondary : scheme.primary,
                    ),
                    title: Text(
                      e.event.name(s.isBn),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${s.formatHijri(e.event.day, e.event.month, e.hijriYear)}\n${s.formatGregorian(e.date)}',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    trailing: Text(
                      s.daysAway(e.daysAway),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: i == 0 ? scheme.secondary : muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            s.moonNote,
            style: TextStyle(fontSize: 12, height: 1.45, color: muted),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
