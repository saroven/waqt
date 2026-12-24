import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

class TasbihScreen extends StatelessWidget {
  final AppState state;

  const TasbihScreen({super.key, required this.state});

  static const List<int> _targets = [33, 99, 100, 0];

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    final count = state.tasbihCount;
    final target = state.tasbihTarget;
    final progress = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;
    final completed = target > 0 && count >= target;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.tasbihCounter),
        actions: [
          IconButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              state.resetTasbih();
            },
            tooltip: s.reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Target chips
              Row(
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
                              ? (isDark ? const Color(0xFF00211A) : Colors.white)
                              : null,
                        ),
                      ),
                      selected: selected,
                      selectedColor: primary,
                      showCheckmark: false,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();
                        state.setTasbihTarget(t);
                      },
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Text(
                '${s.totalToday}: ${s.formatDigits('${state.tasbihTotal}')}',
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
                      final hitTarget = await state.incrementTasbih();
                      if (hitTarget) {
                        HapticFeedback.heavyImpact();
                      } else {
                        HapticFeedback.lightImpact();
                      }
                    },
                    child: SizedBox(
                      width: 268,
                      height: 268,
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
                                  fontSize: 64,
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
              const SizedBox(height: 20),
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
