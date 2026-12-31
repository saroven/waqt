import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/insights/salah_insights.dart';
import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import 'glass.dart';

/// Logs today's prayers without leaving the Today tab.
class QuickSalahLog extends StatelessWidget {
  final AppState state;

  const QuickSalahLog({super.key, required this.state});

  static SalahStatus _next(SalahStatus current) => switch (current) {
        SalahStatus.none || SalahStatus.missed => SalahStatus.offered,
        SalahStatus.offered => SalahStatus.jamat,
        SalahStatus.jamat => SalahStatus.none,
      };

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final sch = state.schedule;
    final isFriday = sch.date.weekday == DateTime.friday;
    final done = sch.prayers
        .where((p) => isPrayed(state.salahStatus(sch.date, p.type)))
        .length;

    void onTap(PrayerItem p, bool due) {
      if (due) {
        HapticFeedback.selectionClick();
        state.setSalahStatus(
          sch.date,
          p.type,
          _next(state.salahStatus(sch.date, p.type)),
        );
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(s.notDueYet),
            duration: const Duration(seconds: 2),
          ),
        );
    }

    Widget item(PrayerItem p) {
      // Read at build time; the state rebuilds at every Waqt change.
      final due = !state.currentLocationNow.isBefore(p.startTime);
      final status = state.salahStatus(sch.date, p.type);
      final (Color color, IconData? icon, String label) = switch (status) {
        SalahStatus.offered => (
            scheme.primary,
            Icons.check_rounded,
            s.statusOffered,
          ),
        SalahStatus.jamat => (
            scheme.secondary,
            Icons.groups_rounded,
            s.statusJamat,
          ),
        SalahStatus.missed => (
            scheme.error,
            Icons.close_rounded,
            s.statusMissed,
          ),
        SalahStatus.none => (muted, null, ''),
      };
      final filled = status != SalahStatus.none;
      final name = s.prayerName(p.type, isFriday: isFriday);

      return Expanded(
        child: Semantics(
          button: true,
          enabled: due,
          label: filled ? '$name, $label' : name,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onTap(p, due),
            child: Opacity(
              opacity: due ? 1 : 0.5,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: filled ? color : color.withValues(alpha: 0.10),
                        border: Border.all(
                          color: color.withValues(alpha: filled ? 1 : 0.4),
                          width: 1.5,
                        ),
                      ),
                      child: icon == null
                          ? null
                          : Icon(
                              icon,
                              size: 21,
                              color: status == SalahStatus.jamat
                                  ? scheme.onSecondary
                                  : status == SalahStatus.missed
                                      ? scheme.onError
                                      : scheme.onPrimary,
                            ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return GlassCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.quickLogTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  s.formatDigits('$done/5'),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: done == 5 ? scheme.secondary : scheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
            child: Text(
              s.quickLogHint,
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final p in sch.prayers) item(p)],
          ),
        ],
      ),
    );
  }
}
