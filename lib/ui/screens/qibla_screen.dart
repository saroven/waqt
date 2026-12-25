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

  Future<void> _showCalibrationGuide() async {
    final s = widget.state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.screen_rotation_rounded, color: primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.qiblaCalibrationTitle,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                s.qiblaCalibrationStep1,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                s.qiblaCalibrationStep2,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
              const SizedBox(height: 8),
              Text(
                s.qiblaCalibrationStep3,
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(s.qiblaGotIt),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ({String label, Color color, IconData icon, bool isLow}) _accuracyInfo(
    double? accuracy,
    bool hasSensor,
    Color primary,
    Color gold,
    Color muted,
  ) {
    final s = widget.state.s;
    if (!hasSensor) {
      return (
        label: s.noSensorTitle,
        color: gold,
        icon: Icons.sensors_off_rounded,
        isLow: false,
      );
    }
    if (accuracy == null || accuracy > 30) {
      return (
        label: s.qiblaAccuracyLow,
        color: const Color(0xFFE07A5F),
        icon: Icons.warning_amber_rounded,
        isLow: true,
      );
    }
    if (accuracy > 15) {
      return (
        label: s.qiblaAccuracyMedium,
        color: gold,
        icon: Icons.gps_fixed_rounded,
        isLow: false,
      );
    }
    return (
      label: s.qiblaAccuracyHigh,
      color: primary,
      icon: Icons.verified_rounded,
      isLow: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final bearing = widget.state.schedule.qiblaBearing;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.qiblaCompass),
        actions: [
          TextButton.icon(
            onPressed: _showCalibrationGuide,
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: Text(
              s.qiblaCalibrateBtn,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<CompassEvent>(
          stream: FlutterCompass.events,
          builder: (context, snapshot) {
            final heading = snapshot.data?.heading;
            final accuracy = snapshot.data?.accuracy;
            final waiting =
                snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData &&
                    !snapshot.hasError;
            final hasSensor = heading != null && !snapshot.hasError;

            final double diff = hasSensor
                ? ((bearing - heading + 540) % 360) - 180
                : bearing;
            final isAligned = hasSensor && diff.abs() <= 5;
            final acc = _accuracyInfo(accuracy, hasSensor, primary, gold, muted);

            if (isAligned && !_wasAligned) {
              _wasAligned = true;
              HapticFeedback.mediumImpact();
            } else if (!isAligned && _wasAligned) {
              _wasAligned = false;
            }

            final String guidanceText;
            if (!hasSensor) {
              guidanceText = waiting ? s.qiblaSensorWaiting : s.turnPhone;
            } else if (isAligned) {
              guidanceText = s.aligned;
            } else {
              final degText = s.formatDigits(diff.abs().toStringAsFixed(0));
              guidanceText = diff > 0
                  ? '${s.qiblaTurnRight} $degText°'
                  : '${s.qiblaTurnLeft} $degText°';
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.state.location.displayName(s.isBn),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (hasSensor && !isAligned)
                                    Icon(
                                      diff > 0
                                          ? Icons.rotate_right_rounded
                                          : Icons.rotate_left_rounded,
                                      size: 15,
                                      color: gold,
                                    ),
                                  if (hasSensor && !isAligned)
                                    const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      guidanceText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: isAligned || hasSensor
                                            ? FontWeight.w700
                                            : FontWeight.w400,
                                        color: isAligned
                                            ? primary
                                            : (hasSensor ? gold : muted),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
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
                  const SizedBox(height: 10),
                  // Sensor status & accuracy chips
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _StatusPill(
                        icon: hasSensor
                            ? Icons.sensors_rounded
                            : (waiting
                                ? Icons.hourglass_top_rounded
                                : Icons.sensors_off_rounded),
                        label: hasSensor
                            ? s.qiblaSensorActive
                            : (waiting
                                ? s.qiblaSensorWaiting
                                : s.noSensorTitle),
                        color: hasSensor ? primary : muted,
                      ),
                      if (hasSensor)
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: _showCalibrationGuide,
                          child: _StatusPill(
                            icon: acc.icon,
                            label: accuracy != null
                                ? '${acc.label} (±${s.formatDigits(accuracy.toStringAsFixed(0))}°)'
                                : acc.label,
                            color: acc.color,
                          ),
                        ),
                    ],
                  ),
                  if (hasSensor && acc.isLow) ...[
                    const SizedBox(height: 10),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _showCalibrationGuide,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE07A5F).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                const Color(0xFFE07A5F).withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.screen_rotation_rounded,
                              size: 18,
                              color: Color(0xFFE07A5F),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.calibrateTip,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFE07A5F),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Color(0xFFE07A5F),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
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
                                  if (hasSensor && !isAligned)
                                    Text(
                                      s.qiblaDegreeAway,
                                      style: TextStyle(
                                        fontSize: 11,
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
                  if (!hasSensor && !waiting)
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
                    TextButton.icon(
                      onPressed: _showCalibrationGuide,
                      icon: Icon(
                        Icons.help_outline_rounded,
                        size: 16,
                        color: muted,
                      ),
                      label: Text(
                        s.calibrateTip,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ),
                  const SizedBox(height: 4),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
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
