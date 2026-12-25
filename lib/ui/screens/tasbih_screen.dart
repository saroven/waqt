import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/daily_reflection.dart';
import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

class TasbihScreen extends StatefulWidget {
  final AppState state;
  final DailyDhikr? initialDhikr;
  final AmlCategory? amlCategory;

  const TasbihScreen({
    super.key,
    required this.state,
    this.initialDhikr,
    this.amlCategory,
  });

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  static const List<int> _baseTargets = [33, 99, 100, 0];
  static const List<({String ar, String en, String bn})> _basePhrases = [
    (ar: 'سُبْحَانَ اللَّهِ', en: 'SubhanAllah', bn: 'সুবহানাল্লাহ'),
    (ar: 'الْحَمْدُ لِلَّهِ', en: 'Alhamdulillah', bn: 'আলহামদুলিল্লাহ'),
    (ar: 'اللَّهُ أَكْبَرُ', en: 'Allahu Akbar', bn: 'আল্লাহু আকবার'),
    (ar: 'أَسْتَغْفِرُ اللَّهَ', en: 'Astaghfirullah', bn: 'আস্তাগফিরুল্লাহ'),
    (ar: 'لَا إِلَهَ إِلَّا اللَّهُ', en: 'La ilaha illallah', bn: 'লা ইলাহা ইল্লাল্লাহ'),
    (
      ar: 'اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
      en: 'Durood Sharif',
      bn: 'দরুদ শরিফ',
    ),
  ];

  late final List<({String ar, String en, String bn})> _phrases;
  late final List<int> _targets;
  int _phraseIdx = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDhikr;
    final amlCat = widget.amlCategory;

    if (initial != null) {
      _phrases = [
        (ar: initial.arabic, en: initial.titleEn, bn: initial.titleBn),
        ..._basePhrases,
      ];
      _targets = _baseTargets.contains(initial.targetCount)
          ? _baseTargets
          : [initial.targetCount, ..._baseTargets];
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.state.tasbihTarget != initial.targetCount) {
          widget.state.setTasbihTarget(initial.targetCount);
        }
      });
    } else if (amlCat != null) {
      _phrases = switch (amlCat) {
        AmlCategory.durood => [_basePhrases[5]],
        AmlCategory.istighfar => [_basePhrases[3]],
        AmlCategory.zikr => [
            _basePhrases[0],
            _basePhrases[1],
            _basePhrases[2],
            _basePhrases[4],
          ],
        _ => _basePhrases,
      };
      final amlTarget = widget.state.amlTarget(amlCat);
      final amlBaseTargets = _baseTargets.where((t) => t > 0).toList();
      _targets = amlBaseTargets.contains(amlTarget)
          ? amlBaseTargets
          : ([amlTarget, ...amlBaseTargets]..sort());
      _phraseIdx = 0;
    } else {
      _phrases = _basePhrases;
      _targets = _baseTargets;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    final amlCat = widget.amlCategory;
    final count = amlCat != null
        ? widget.state.amlCount(widget.state.schedule.date, amlCat)
        : widget.state.tasbihCount;
    final target = amlCat != null
        ? widget.state.amlTarget(amlCat)
        : widget.state.tasbihTarget;
    final progress = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;
    final completed = target > 0 && count >= target;
    final phrase = _phrases[_phraseIdx];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          amlCat != null ? s.amlName(amlCat) : s.tasbihCounter,
        ),
        actions: [
          IconButton(
            onPressed: () async {
              HapticFeedback.selectionClick();
              if (amlCat != null) {
                final cur =
                    widget.state.amlCount(widget.state.schedule.date, amlCat);
                if (cur <= 0) return;
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dCtx) => AlertDialog(
                    title: Text(s.reset),
                    content: Text(s.resetAmlCatConfirmBody(amlCat)),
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
                  await widget.state.incrementAml(amlCat, delta: -cur);
                }
              } else {
                await widget.state.resetTasbih();
              }
            },
            tooltip: s.reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Column(
            children: [
              // Dhikr phrase chips (only shown when multiple phrases apply)
              if (_phrases.length > 1)
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _phrases.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final selected = idx == _phraseIdx;
                      final p = _phrases[idx];
                      return ChoiceChip(
                        label: Text(
                          s.isBn ? p.bn : p.en,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            color: selected
                                ? (isDark
                                    ? const Color(0xFF00211A)
                                    : Colors.white)
                                : null,
                          ),
                        ),
                        selected: selected,
                        selectedColor: primary,
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _phraseIdx = idx);
                        },
                      );
                    },
                  ),
                )
              else
                Text(
                  s.isBn ? phrase.bn : phrase.en,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: muted,
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                phrase.ar,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: WaqtTheme.arabicStyle(
                  fontSize: phrase.ar.length > 40 ? 20 : 26,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
              const SizedBox(height: 10),
              // Target chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: _targets.map((t) {
                    final selected = target == t;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(
                          t == 0 ? s.freeMode : s.formatDigits('$t'),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? (isDark
                                    ? const Color(0xFF00211A)
                                    : Colors.white)
                                : null,
                          ),
                        ),
                        selected: selected,
                        selectedColor: primary,
                        showCheckmark: false,
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          if (amlCat != null) {
                            widget.state.setAmlTarget(amlCat, t);
                          } else {
                            widget.state.setTasbihTarget(t);
                          }
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                amlCat != null
                    ? s.todayAmlSubtitle(amlCat)
                    : '${s.lifetimeTotal}: ${s.formatDigits('${widget.state.tasbihTotal}')}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
              Expanded(
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () async {
                      bool hitTarget;
                      if (amlCat != null) {
                        await widget.state.incrementAml(amlCat);
                        hitTarget = widget.state.amlCount(
                              widget.state.schedule.date,
                              amlCat,
                            ) ==
                            target;
                      } else {
                        hitTarget = await widget.state.incrementTasbih();
                      }
                      if (hitTarget) {
                        HapticFeedback.heavyImpact();
                      } else {
                        HapticFeedback.lightImpact();
                      }
                    },
                    child: SizedBox(
                      width: 256,
                      height: 256,
                      child: CustomPaint(
                        painter: _TasbihRingPainter(
                          progress: target > 0 ? progress : 1.0,
                          primary: completed ? gold : primary,
                          trackColor: isDark
                              ? WaqtColors.darkBorder
                              : WaqtColors.lightBorder,
                          fillColor:
                              isDark ? WaqtColors.darkSurface : Colors.white,
                          subtle: target == 0,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                s.formatDigits('$count'),
                                style: TextStyle(
                                  fontSize: 60,
                                  fontWeight: FontWeight.w800,
                                  color: completed ? gold : primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              if (target > 0)
                                Text(
                                  '/ ${s.formatDigits('$target')}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedOpacity(
                opacity: completed ? 1.0 : 0.75,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  completed ? s.cycleComplete : s.tapToCount,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: completed ? FontWeight.w700 : FontWeight.w500,
                    color: completed ? gold : muted,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _TasbihRingPainter extends CustomPainter {
  final double progress;
  final Color primary;
  final Color trackColor;
  final Color fillColor;
  final bool subtle;

  const _TasbihRingPainter({
    required this.progress,
    required this.primary,
    required this.trackColor,
    required this.fillColor,
    required this.subtle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 14;

    canvas.drawCircle(center, radius - 6, Paint()..color = fillColor);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    final sweep = (subtle ? 1.0 : progress) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = subtle ? primary.withValues(alpha: 0.35) : primary
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 10,
    );
  }

  @override
  bool shouldRepaint(covariant _TasbihRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primary != primary ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor;
  }
}
