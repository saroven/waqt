import 'package:material_ui/material_ui.dart';

import '../../core/insights/salah_insights.dart';
import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../tool_registry.dart';
import '../widgets/glass.dart';
import 'salah_tracker_screen.dart';

class InsightsScreen extends StatelessWidget {
  final AppState state;

  const InsightsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final data = state.salahInsights();
    String pct(double v) => '${s.formatDigits('${(v * 100).round()}')}%';
    String num(int v) => s.formatDigits('$v');

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          MediaQuery.paddingOf(context).bottom + 20,
        ),
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  s.insightsTitle,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => pushScreen(
                  context,
                  state,
                  () => SalahTrackerScreen(state: state),
                ),
                child: Text(s.openSalahLog),
              ),
            ],
          ),
          const SizedBox(height: 10),
          HeroPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _HeroStat(
                        icon: Icons.local_fire_department_rounded,
                        label: s.currentStreak,
                        value: num(data.currentStreak),
                        unit: s.days,
                      ),
                    ),
                    Expanded(
                      child: _HeroStat(
                        icon: Icons.emoji_events_rounded,
                        label: s.bestStreak,
                        value: num(data.bestStreak),
                        unit: s.days,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  data.isEmpty ? s.insightsEmpty : s.streakRule,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _RateCard(
                  label: s.completion,
                  value: pct(data.completionRate),
                  rate: data.completionRate,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RateCard(
                  label: s.inJamat,
                  value: pct(data.jamatRate),
                  rate: data.jamatRate,
                  color: scheme.secondary,
                ),
              ),
            ],
          ),
          SectionLabel(s.last35Days),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: _Heatmap(state: state, data: data),
          ),
          SectionLabel(s.byPrayer),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              children: [
                for (final p in PrayerType.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(
                            s.prayerName(p),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _Bar(
                            value: data.rateByPrayer[p]!,
                            color: scheme.primary,
                          ),
                        ),
                        SizedBox(
                          width: 48,
                          child: Text(
                            pct(data.rateByPrayer[p]!),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: muted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SectionLabel(s.achievements),
          _Achievements(state: state, bestStreak: data.bestStreak),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;

  const _HeroStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final soft = Colors.white.withValues(alpha: 0.86);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: WaqtColors.heroGold),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, color: soft),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            text: value,
            style: const TextStyle(
              fontSize: 36,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            children: [
              TextSpan(
                text: ' $unit',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: soft,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RateCard extends StatelessWidget {
  final String label;
  final String value;
  final double rate;
  final Color color;

  const _RateCard({
    required this.label,
    required this.value,
    required this.rate,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          _Bar(value: rate, color: color),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double value;
  final Color color;

  const _Bar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 8,
        color: color,
        backgroundColor: color.withValues(alpha: 0.14),
      ),
    );
  }
}

/// Five rows of seven days, oldest first, shaded by prayers logged.
class _Heatmap extends StatelessWidget {
  final AppState state;
  final SalahInsights data;

  const _Heatmap({required this.state, required this.data});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    Color shade(int prayed) => prayed == 0
        ? muted.withValues(alpha: 0.13)
        : scheme.primary.withValues(alpha: 0.16 + 0.168 * prayed);

    return Column(
      children: [
        for (var row = 0; row < data.days.length ~/ 7; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                for (var col = 0; col < 7; col++) ...[
                  if (col > 0) const SizedBox(width: 6),
                  Expanded(
                    child: Builder(builder: (_) {
                      final i = row * 7 + col;
                      final d = data.days[i];
                      final label =
                          s.heatmapDay(s.formatGregorian(d.date), d.prayed);
                      return Tooltip(
                        message: label,
                        triggerMode: TooltipTriggerMode.tap,
                        child: Container(
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: shade(d.prayed),
                            borderRadius: BorderRadius.circular(9),
                            border: i == data.days.length - 1
                                ? Border.all(
                                    color: scheme.secondary,
                                    width: 1.5,
                                  )
                                : null,
                          ),
                          child: Text(
                            s.formatDigits('${d.date.day}'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: d.prayed >= 4 ? scheme.onPrimary : muted,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(s.less, style: TextStyle(fontSize: 11, color: muted)),
            const SizedBox(width: 6),
            for (var n = 0; n <= 5; n++)
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: shade(n),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            const SizedBox(width: 2),
            Text(s.more, style: TextStyle(fontSize: 11, color: muted)),
          ],
        ),
      ],
    );
  }
}

class _Achievements extends StatelessWidget {
  final AppState state;
  final int bestStreak;

  const _Achievements({required this.state, required this.bestStreak});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final items = <(String, IconData, int, int)>[
      ('streak7', Icons.local_fire_department_rounded, bestStreak, 7),
      ('streak30', Icons.whatshot_rounded, bestStreak, 30),
      ('prayed100', Icons.mosque_rounded, state.totalPrayedCount, 100),
      ('jamat40', Icons.groups_rounded, state.totalJamatCount, 40),
      ('tasbih1000', Icons.touch_app_rounded, state.tasbihTotal, 1000),
      ('khatam', Icons.menu_book_rounded, state.quranPagesRead, 604),
    ];

    Widget tile((String, IconData, int, int) item) {
      final (id, icon, value, goal) = item;
      final done = value >= goal;
      final color = done ? scheme.secondary : scheme.onSurfaceVariant;
      final shown = value > goal ? goal : value;
      return GlassCard(
        tint: done ? scheme.secondary : null,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            IconBadge(
              icon: done ? Icons.verified_rounded : icon,
              color: color,
              size: 36,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.achievementName(id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    s.formatDigits('$shown/$goal'),
                    style: TextStyle(fontSize: 11.5, color: color),
                  ),
                  const SizedBox(height: 4),
                  _Bar(value: shown / goal, color: color),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(child: tile(items[i])),
                const SizedBox(width: 10),
                Expanded(child: tile(items[i + 1])),
              ],
            ),
          ),
      ],
    );
  }
}
