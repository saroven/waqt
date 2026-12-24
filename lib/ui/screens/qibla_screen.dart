import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';

class QiblaScreen extends StatefulWidget {
  final AppState state;

  const QiblaScreen({super.key, required this.state});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  bool _wasAligned = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final bearing = widget.state.schedule.qiblaBearing;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(title: Text(s.qiblaCompass)),
      body: SafeArea(
        child: StreamBuilder<CompassEvent>(
          stream: FlutterCompass.events,
          builder: (context, snapshot) {
            final heading = snapshot.data?.heading;
            final hasSensor = heading != null && !snapshot.hasError;

            final double diff = hasSensor
                ? ((bearing - heading + 540) % 360) - 180
                : bearing;
            final isAligned = hasSensor && diff.abs() <= 5;

            if (isAligned && !_wasAligned) {
              _wasAligned = true;
              HapticFeedback.mediumImpact();
            } else if (!isAligned && _wasAligned) {
              _wasAligned = false;
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isAligned
                          ? primary.withValues(alpha: 0.14)
                          : (isDark ? WaqtColors.darkSurface : Colors.white),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isAligned
                            ? primary
                            : (isDark
                                ? WaqtColors.darkBorder
                                : WaqtColors.lightBorder),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.state.location.displayName(s.isBn),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              isAligned ? s.aligned : s.turnPhone,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isAligned
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: isAligned ? primary : muted,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              s.qiblaBearing,
                              style: TextStyle(fontSize: 10, color: muted),
                            ),
                            Text(
                              '${s.formatDigits(bearing.toStringAsFixed(1))}°',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: isAligned ? primary : gold,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 310),
                          child: CustomPaint(
                            painter: _CompassPainter(
                              headingDeg: heading ?? 0,
                              qiblaDeg: bearing,
                              primary: primary,
                              gold: gold,
                              muted: muted,
                              isAligned: isAligned,
                              isDark: isDark,
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.mosque_rounded,
                                    size: 32,
                                    color: isAligned ? primary : gold,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    hasSensor
                                        ? '${s.formatDigits(diff.abs().toStringAsFixed(0))}°'
                                        : '${s.formatDigits(bearing.toStringAsFixed(0))}°',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: isAligned ? primary : null,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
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
                  if (!hasSensor)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline_rounded, color: gold),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.noSensorTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.noSensorBody,
                                    style: TextStyle(fontSize: 12, color: muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Text(
                      s.calibrateTip,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  final double headingDeg;
  final double qiblaDeg;
  final Color primary;
  final Color gold;
  final Color muted;
  final bool isAligned;
  final bool isDark;

  const _CompassPainter({
    required this.headingDeg,
    required this.qiblaDeg,
    required this.primary,
    required this.gold,
    required this.muted,
    required this.isAligned,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 10;

    // Outer ring
    final ringPaint = Paint()
      ..color = isAligned
          ? primary
          : (isDark ? WaqtColors.darkBorder : WaqtColors.lightBorder)
      ..style = PaintingStyle.stroke
      ..strokeWidth = isAligned ? 4 : 2;
    canvas.drawCircle(center, radius, ringPaint);

    // Subtle fill
    final fillPaint = Paint()
      ..color = isDark ? WaqtColors.darkSurface : Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius - 2, fillPaint);

    // Rotate dial opposite to device heading
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-headingDeg * math.pi / 180);

    // Degree tick marks
    final tickPaint = Paint()
      ..color = muted.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;
    for (var deg = 0; deg < 360; deg += 15) {
      final rad = (deg - 90) * math.pi / 180;
      final isMajor = deg % 90 == 0;
      final inner = radius - (isMajor ? 18 : 10);
      final outer = radius - 4;
      canvas.drawLine(
        Offset(math.cos(rad) * inner, math.sin(rad) * inner),
        Offset(math.cos(rad) * outer, math.sin(rad) * outer),
        tickPaint..strokeWidth = isMajor ? 2.5 : 1.2,
      );
    }

    // Cardinal labels (N/E/S/W)
    final labels = {'N': 0, 'E': 90, 'S': 180, 'W': 270};
    for (final entry in labels.entries) {
      final rad = (entry.value - 90) * math.pi / 180;
      final textOffset = Offset(
        math.cos(rad) * (radius - 32),
        math.sin(rad) * (radius - 32),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: entry.key,
          style: TextStyle(
            color: entry.key == 'N' ? primary : muted,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(textOffset.dx - tp.width / 2, textOffset.dy - tp.height / 2),
      );
    }

    // Qibla pointer needle
    final qRad = (qiblaDeg - 90) * math.pi / 180;
    final tip = Offset(
      math.cos(qRad) * (radius - 14),
      math.sin(qRad) * (radius - 14),
    );
    final left = Offset(
      math.cos(qRad + 0.14) * (radius * 0.48),
      math.sin(qRad + 0.14) * (radius * 0.48),
    );
    final right = Offset(
      math.cos(qRad - 0.14) * (radius * 0.48),
      math.sin(qRad - 0.14) * (radius * 0.48),
    );

    final needlePath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();
    canvas.drawPath(
      needlePath,
      Paint()..color = isAligned ? primary : gold,
    );

    // Dot at Kaaba rim
    canvas.drawCircle(tip, 6, Paint()..color = isAligned ? primary : gold);
    canvas.restore();

    // Fixed top reference marker
    final markerPath = Path()
      ..moveTo(center.dx, center.dy - radius - 10)
      ..lineTo(center.dx - 7, center.dy - radius + 2)
      ..lineTo(center.dx + 7, center.dy - radius + 2)
      ..close();
    canvas.drawPath(
      markerPath,
      Paint()..color = isAligned ? primary : muted,
    );
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) {
    return oldDelegate.headingDeg != headingDeg ||
        oldDelegate.qiblaDeg != qiblaDeg ||
        oldDelegate.isAligned != isAligned ||
        oldDelegate.isDark != isDark;
  }
}
