import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../screens/quran_goal_screen.dart';
import '../screens/tasbih_screen.dart';
import '../theme/waqt_theme.dart';
import 'share_card_sheet.dart';

class DailyAmlCard extends StatelessWidget {
  final AppState state;

  const DailyAmlCard({super.key, required this.state});

  IconData _iconFor(AmlCategory cat) {
    return switch (cat) {
      AmlCategory.quran => Icons.menu_book_rounded,
      AmlCategory.hadith => Icons.auto_stories_outlined,
      AmlCategory.durood => Icons.favorite_border_rounded,
      AmlCategory.istighfar => Icons.spa_outlined,
      AmlCategory.zikr => Icons.wb_sunny_outlined,
    };
  }

  void _openAml(BuildContext context, AmlCategory cat) {
    HapticFeedback.selectionClick();
    switch (cat) {
      case AmlCategory.quran:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ListenableBuilder(
              listenable: state,
              builder: (_, _) => QuranGoalScreen(state: state),
            ),
          ),
        );
      case AmlCategory.hadith:
        _showHadithSheet(context);
      case AmlCategory.durood:
      case AmlCategory.istighfar:
      case AmlCategory.zikr:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ListenableBuilder(
              listenable: state,
              builder: (_, _) => TasbihScreen(
                state: state,
                amlCategory: cat,
              ),
            ),
          ),
        );
    }
  }

  Future<void> _showHadithSheet(BuildContext context) async {
    final s = state.s;
    final hadith = state.todayHadith;
    final alreadyDone =
        state.isAmlDone(state.schedule.date, AmlCategory.hadith);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final primary =
            isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
        final muted =
            isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.todayHadithLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hadith.title(s.isBn),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                hadith.arabic,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: WaqtTheme.arabicStyle(
                  fontSize: state.duaArabicSize,
                  height: 1.9,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                hadith.meaning(s.isBn),
                style: const TextStyle(fontSize: 14, height: 1.55),
              ),
              const SizedBox(height: 10),
              Text(
                hadith.reference,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => showShareCardSheet(
                      ctx,
                      state: state,
                      heading: hadith.title(s.isBn),
                      arabic: hadith.arabic,
                      transliteration: '',
                      meaning: hadith.meaning(s.isBn),
                      reference: hadith.reference,
                    ),
                    icon: const Icon(Icons.ios_share_rounded, size: 17),
                    label: Text(s.shareCard),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: alreadyDone
                          ? () => Navigator.of(ctx).pop()
                          : () async {
                              HapticFeedback.mediumImpact();
                              await state.incrementAml(AmlCategory.hadith);
                              if (ctx.mounted) Navigator.of(ctx).pop();
                            },
                      icon: Icon(
                        alreadyDone
                            ? Icons.check_circle_rounded
                            : Icons.check_rounded,
                        size: 18,
                      ),
                      label: Text(
                        alreadyDone ? s.alreadyRead : s.markAsRead,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showTargetsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListenableBuilder(
        listenable: state,
        builder: (ctx, _) {
          final s = state.s;
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final primary =
              isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
          final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
          final muted =
              isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
          final today = state.schedule.date;
          final weekly = state.weeklyAmlCounts(today);
          final streak = state.amlStreak(today);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: muted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.amlTargetsTitle,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${s.formatDigits('$streak')} ${s.amlStreakLabel}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: gold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // 7-day consistency bars
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: weekly.map((entry) {
                    final frac = (entry.done / 5.0).clamp(0.0, 1.0);
                    return Column(
                      children: [
                        Container(
                          width: 24,
                          height: 48,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: muted.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: FractionallySizedBox(
                            heightFactor: frac == 0 ? 0.08 : frac,
                            child: Container(
                              decoration: BoxDecoration(
                                color: entry.done == 5
                                    ? gold
                                    : (entry.done > 0
                                        ? primary
                                        : muted.withValues(alpha: 0.2)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.formatDigits('${entry.date.day}'),
                          style: TextStyle(fontSize: 10.5, color: muted),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Text(
                  s.amlStreakNote,
                  style: TextStyle(fontSize: 11.5, color: muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Divider(),
                for (final cat in AmlCategory.values)
                  Builder(builder: (_) {
                    final t = state.amlTarget(cat);
                    final isDhikr = cat != AmlCategory.quran &&
                        cat != AmlCategory.hadith;
                    final presets = const [33, 50, 99, 100, 200];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            leading: Icon(_iconFor(cat), color: primary, size: 20),
                            title: Text(
                              s.amlName(cat),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: t > 1
                                      ? () => state.setAmlTarget(cat, t - 1)
                                      : null,
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                    size: 20,
                                  ),
                                ),
                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () async {
                                    final maxVal =
                                        cat == AmlCategory.quran ? 60 : 10000;
                                    final parsed = await showDialog<int>(
                                      context: ctx,
                                      builder: (_) => _TargetNumberDialog(
                                        title: s.setTargetTitle(cat),
                                        initialValue: t,
                                        maxVal: maxVal,
                                        cancelLabel: s.cancel,
                                        saveLabel: s.save,
                                      ),
                                    );
                                    if (parsed != null && parsed >= 1) {
                                      await state.setAmlTarget(cat, parsed);
                                    }
                                  },
                                  child: Container(
                                    width: 44,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    alignment: Alignment.center,
                                    child: Text(
                                      s.formatDigits('$t'),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                        color: primary,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () =>
                                      state.setAmlTarget(cat, t + 1),
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isDhikr)
                            Padding(
                              padding: const EdgeInsets.only(left: 36, bottom: 6),
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: presets.map((p) {
                                  final selected = t == p;
                                  return ChoiceChip(
                                    visualDensity: VisualDensity.compact,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    showCheckmark: false,
                                    selectedColor: primary,
                                    selected: selected,
                                    label: Text(
                                      s.formatDigits('$p'),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: selected
                                            ? (isDark
                                                ? const Color(0xFF00211A)
                                                : Colors.white)
                                            : null,
                                      ),
                                    ),
                                    onSelected: (_) {
                                      HapticFeedback.selectionClick();
                                      state.setAmlTarget(cat, p);
                                    },
                                  );
                                }).toList(),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: ctx,
                      builder: (dCtx) => AlertDialog(
                        title: Text(s.resetTodayAmlConfirmTitle),
                        content: Text(s.resetTodayAmlConfirmBody),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(dCtx).pop(false),
                            child: Text(s.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(dCtx).pop(true),
                            child: Text(s.resetTodayAml),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await state.resetTodayAml();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    }
                  },
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(s.resetTodayAml),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final today = state.schedule.date;
    final doneTotal = state.amlDoneCount(today);
    final nextCat = state.nextIncompleteAml(today);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 10, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.eco_outlined, size: 16, color: primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${s.amlHeader} • ${s.formatDigits('$doneTotal')}/${s.formatDigits('5')}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  tooltip: s.amlTargetsTitle,
                  onPressed: () => _showTargetsSheet(context),
                  icon: Icon(Icons.more_vert_rounded, size: 20, color: muted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                s.amlHeadline,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                s.amlSubtitle,
                style: TextStyle(
                  fontSize: 13,
                  color: muted,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: AmlCategory.values.map((cat) {
                  final count = state.amlCount(today, cat);
                  final target = state.amlTarget(cat);
                  final done = count >= target;
                  final isNext = nextCat == cat;
                  final progress =
                      target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;

                  return Expanded(
                    child: _AmlCircleItem(
                      icon: _iconFor(cat),
                      label: s.amlName(cat),
                      counter:
                          '${s.formatDigits('$count')}/${s.formatDigits('$target')}',
                      progress: progress,
                      done: done,
                      isNext: isNext,
                      primary: primary,
                      muted: muted,
                      isDark: isDark,
                      onTap: () => _openAml(context, cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: SizedBox(
                height: 46,
                child: FilledButton(
                  onPressed: nextCat != null
                      ? () => _openAml(context, nextCat)
                      : () => _showTargetsSheet(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor:
                        isDark ? const Color(0xFF00211A) : Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          s.amlCta(nextCat),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (nextCat != null) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 17),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmlCircleItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String counter;
  final double progress;
  final bool done;
  final bool isNext;
  final Color primary;
  final Color muted;
  final bool isDark;
  final VoidCallback onTap;

  const _AmlCircleItem({
    required this.icon,
    required this.label,
    required this.counter,
    required this.progress,
    required this.done,
    required this.isNext,
    required this.primary,
    required this.muted,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final trackColor = primary.withValues(alpha: isDark ? 0.2 : 0.12);
    final fillBg = done
        ? primary
        : (isNext ? primary.withValues(alpha: 0.16) : Colors.transparent);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 50,
              height: 50,
              child: CustomPaint(
                painter: _AmlRingPainter(
                  progress: progress,
                  primary: primary,
                  trackColor: trackColor,
                  halo: isNext && !done,
                ),
                child: Center(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: fillBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      done ? Icons.check_rounded : icon,
                      size: 19,
                      color: done
                          ? (isDark ? const Color(0xFF00211A) : Colors.white)
                          : primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isNext || done ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              counter,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmlRingPainter extends CustomPainter {
  final double progress;
  final Color primary;
  final Color trackColor;
  final bool halo;

  const _AmlRingPainter({
    required this.progress,
    required this.primary,
    required this.trackColor,
    required this.halo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    if (halo) {
      canvas.drawCircle(
        center,
        size.width / 2 - 1,
        Paint()..color = primary.withValues(alpha: 0.14),
      );
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AmlRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.halo != halo ||
      oldDelegate.primary != primary;
}

class _TargetNumberDialog extends StatefulWidget {
  final String title;
  final int initialValue;
  final int maxVal;
  final String cancelLabel;
  final String saveLabel;

  const _TargetNumberDialog({
    required this.title,
    required this.initialValue,
    required this.maxVal,
    required this.cancelLabel,
    required this.saveLabel,
  });

  @override
  State<_TargetNumberDialog> createState() => _TargetNumberDialogState();
}

class _TargetNumberDialogState extends State<_TargetNumberDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.initialValue}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        autofocus: true,
        decoration: InputDecoration(hintText: '1–${widget.maxVal}'),
        onSubmitted: (v) => Navigator.of(context).pop(int.tryParse(v)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(int.tryParse(_controller.text)),
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}
