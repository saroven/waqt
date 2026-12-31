import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/glass.dart';

class SalahTrackerScreen extends StatefulWidget {
  final AppState state;

  const SalahTrackerScreen({super.key, required this.state});

  @override
  State<SalahTrackerScreen> createState() => _SalahTrackerScreenState();
}

class _SalahTrackerScreenState extends State<SalahTrackerScreen> {
  int _dayOffset = 0;

  DateTime get _selectedDate {
    final locNow = widget.state.currentLocationNow;
    return DateTime(locNow.year, locNow.month, locNow.day)
        .add(Duration(days: _dayOffset));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final danger = const Color(0xFFE07A5F);

    final locNow = widget.state.currentLocationNow;
    final today = DateTime(locNow.year, locNow.month, locNow.day);
    final selected = _selectedDate;
    final isFriday = selected.weekday == DateTime.friday;
    final summary = widget.state.weeklySalahSummary(today);
    final pct = ((summary.offered / summary.total) * 100).round();

    return Scaffold(
      appBar: GlassAppBar(title: Text(s.salahTracker)),
      extendBodyBehindAppBar: true,
      body: ListView(
        padding: pagePadding(context, top: 8, bottom: 28),
        children: [
          // Weekly consistency summary card
          GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          s.weeklyConsistency,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${s.formatDigits('$pct')}%',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: summary.offered / summary.total,
                      minHeight: 7,
                      backgroundColor: muted.withValues(alpha: 0.16),
                      valueColor: AlwaysStoppedAnimation<Color>(primary),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${s.statusOffered}: ${s.formatDigits('${summary.offered}')}/${s.formatDigits('${summary.total}')}',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      Text(
                        '${s.statusJamat}: ${s.formatDigits('${summary.jamat}')}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (idx) {
                      final d = today.subtract(Duration(days: 6 - idx));
                      final isSel = d.year == selected.year &&
                          d.month == selected.month &&
                          d.day == selected.day;
                      return Column(
                        children: [
                          Text(
                            s.formatDigits('${d.day}'),
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight:
                                  isSel ? FontWeight.w800 : FontWeight.w500,
                              color: isSel ? primary : muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Column(
                            children: PrayerType.values.map((p) {
                              final st = widget.state.salahStatus(d, p);
                              final Color dotColor = switch (st) {
                                SalahStatus.offered => primary,
                                SalahStatus.jamat => gold,
                                SalahStatus.missed => danger,
                                SalahStatus.none =>
                                  muted.withValues(alpha: 0.22),
                              };
                              return Container(
                                width: 10,
                                height: 6,
                                margin: const EdgeInsets.symmetric(vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: dotColor,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Day selector + 5-prayer checklist
          GlassCard(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() => _dayOffset--),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                      Expanded(
                        child: Text(
                          _dayOffset == 0
                              ? '${s.tabToday} • ${s.formatGregorian(selected)}'
                              : s.formatGregorian(selected),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _dayOffset < 0
                            ? () => setState(() => _dayOffset++)
                            : null,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                for (var i = 0; i < PrayerType.values.length; i++) ...[
                  if (i > 0) const Divider(),
                  _SalahRow(
                    prayer: PrayerType.values[i],
                    isFriday: isFriday,
                    status:
                        widget.state.salahStatus(selected, PrayerType.values[i]),
                    state: widget.state,
                    primary: primary,
                    gold: gold,
                    danger: danger,
                    onSelect: (st) {
                      HapticFeedback.selectionClick();
                      final current = widget.state
                          .salahStatus(selected, PrayerType.values[i]);
                      widget.state.setSalahStatus(
                        selected,
                        PrayerType.values[i],
                        current == st ? SalahStatus.none : st,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Qaza counter card
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.qazaCounterTitle.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                    color: muted,
                  ),
                ),
                Text(
                  s.formatDigits('${widget.state.totalQazaCount}'),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: gold,
                  ),
                ),
              ],
            ),
          ),
          GlassCard(
            child: Column(
              children: [
                for (var i = 0; i < PrayerType.values.length; i++) ...[
                  if (i > 0) const Divider(),
                  Builder(builder: (_) {
                    final p = PrayerType.values[i];
                    final count = widget.state.qazaCount(p);
                    return ListTile(
                      dense: true,
                      title: Text(
                        s.prayerName(p),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: count > 0
                                ? () {
                                    HapticFeedback.selectionClick();
                                    widget.state.adjustQaza(p, -1);
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                          ),
                          SizedBox(
                            width: 30,
                            child: Text(
                              s.formatDigits('$count'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: count > 0 ? danger : muted,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              widget.state.adjustQaza(p, 1);
                            },
                            icon: const Icon(Icons.add_circle_outline, size: 20),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SalahRow extends StatelessWidget {
  final PrayerType prayer;
  final bool isFriday;
  final SalahStatus status;
  final AppState state;
  final Color primary;
  final Color gold;
  final Color danger;
  final ValueChanged<SalahStatus> onSelect;

  const _SalahRow({
    required this.prayer,
    required this.isFriday,
    required this.status,
    required this.state,
    required this.primary,
    required this.gold,
    required this.danger,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.prayerName(prayer, isFriday: isFriday),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              _StatusChip(
                label: s.statusOffered,
                selected: status == SalahStatus.offered,
                color: primary,
                onTap: () => onSelect(SalahStatus.offered),
              ),
              _StatusChip(
                label: s.statusJamat,
                selected: status == SalahStatus.jamat,
                color: gold,
                onTap: () => onSelect(SalahStatus.jamat),
              ),
              _StatusChip(
                label: s.statusMissed,
                selected: status == SalahStatus.missed,
                color: danger,
                onTap: () => onSelect(SalahStatus.missed),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : Colors.grey.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? color : null,
          ),
        ),
      ),
    );
  }
}
