import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

class QuranGoalScreen extends StatelessWidget {
  final AppState state;

  const QuranGoalScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    final totalRead = state.quranPagesRead;
    final dailyGoal = state.quranDailyGoal;
    final todayRead = state.quranTodayPages;
    final todayProgress = (todayRead / dailyGoal).clamp(0.0, 1.0);
    final goalDone = todayRead >= dailyGoal;
    final khatamPct = (state.quranKhatamProgress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.quranGoalTitle),
        actions: [
          IconButton(
            tooltip: s.markGoalReset,
            onPressed: totalRead > 0
                ? () async {
                    HapticFeedback.selectionClick();
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (dCtx) => AlertDialog(
                        title: Text(s.resetQuranConfirmTitle),
                        content: Text(s.resetQuranConfirmBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dCtx).pop(false),
                            child: Text(s.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(dCtx).pop(true),
                            child: Text(s.reset),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await state.resetQuranProgress();
                    }
                  }
                : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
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
                  s.totalPagesRead.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      s.formatDigits('$totalRead'),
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
                        '/ ${s.formatDigits('604')} ${s.pagesLabel}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: state.quranKhatamProgress,
                    minHeight: 6,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFF3CF87),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${s.juzLabel} ${s.formatDigits('${state.currentQuranJuz}')} / ${s.formatDigits('30')}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF3CF87),
                      ),
                    ),
                    Text(
                      '${s.formatDigits('$khatamPct')}%',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          s.todayProgressLabel,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${s.formatDigits('$todayRead')} / ${s.formatDigits('$dailyGoal')}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: goalDone ? gold : primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: todayProgress,
                      minHeight: 8,
                      backgroundColor: muted.withValues(alpha: 0.16),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        goalDone ? gold : primary,
                      ),
                    ),
                  ),
                  if (goalDone) ...[
                    const SizedBox(height: 8),
                    Text(
                      s.goalComplete,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: gold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          state.addQuranPages(1);
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(s.addOnePage),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          state.addQuranPages(4);
                        },
                        icon: const Icon(Icons.menu_book_rounded, size: 18),
                        label: Text(s.addFourPages),
                      ),
                      OutlinedButton.icon(
                        onPressed: totalRead > 0
                            ? () {
                                HapticFeedback.selectionClick();
                                state.addQuranPages(-1);
                              }
                            : null,
                        icon: const Icon(Icons.remove_rounded, size: 18),
                        label: Text(s.formatDigits('-1')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: Text(
                s.dailyGoalLabel,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${s.formatDigits('$dailyGoal')} ${s.pagesLabel}',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: dailyGoal > 1
                        ? () => state.setQuranDailyGoal(dailyGoal - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  IconButton(
                    onPressed: dailyGoal < 60
                        ? () => state.setQuranDailyGoal(dailyGoal + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
