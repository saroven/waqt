import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import 'glass.dart';

/// Current Waqt, countdown and key times over a sky that follows the day.
class SkyHero extends StatelessWidget {
  final AppState state;

  const SkyHero({super.key, required this.state});

  /// Dark enough at every stop for white text.
  static List<Color>? _sky(PrayerType? current) => switch (current) {
        PrayerType.fajr => const [Color(0xFF2B3A67), Color(0xFF6B4C7A)],
        null => const [Color(0xFF14596F), Color(0xFF1B6F60)],
        PrayerType.dhuhr => null, // Accent colours.
        PrayerType.asr => const [Color(0xFF80501F), Color(0xFF5A3A2E)],
        PrayerType.maghrib => const [Color(0xFF85334D), Color(0xFF3B2A5E)],
        PrayerType.isha => const [Color(0xFF26326B), Color(0xFF0D1437)],
      };

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final sch = state.schedule;
    final isFriday = sch.date.weekday == DateTime.friday;
    final current = sch.currentPrayerType == null
        ? null
        : sch.prayers.firstWhere((p) => p.type == sch.currentPrayerType);
    final jamat = current?.jamatTime ?? sch.nextJamatTime;
    final jamatPassed = current?.jamatTime != null &&
        !state.currentLocationNow.isBefore(current!.jamatTime!);
    final soft = Colors.white.withValues(alpha: 0.86);

    return HeroPanel(
      colors: _sky(sch.currentPrayerType),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                current != null ? s.currentWaqt : s.nextPrayer,
                style: TextStyle(
                  fontSize: 11.5,
                  letterSpacing: s.isBn ? 0 : 1.1,
                  fontWeight: FontWeight.w600,
                  color: soft,
                ),
              ),
              if (state.isMakruhNow)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    s.makruhBadgeShort,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: WaqtColors.heroGold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        s.prayerName(
                          current?.type ?? sch.nextPrayerType,
                          isFriday: isFriday,
                        ),
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        current != null
                            ? s.formatTimeRange(
                                current.startTime,
                                current.endTime,
                              )
                            : s.formatTime(sch.nextPrayerTime),
                        style: TextStyle(fontSize: 13.5, color: soft),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Only these leaves rebuild on the one-second tick.
              ValueListenableBuilder<DateTime>(
                valueListenable: state.clockTick,
                builder: (_, _, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      current != null ? s.endsIn : s.startsIn,
                      style: TextStyle(fontSize: 11.5, color: soft),
                    ),
                    Text(
                      s.formatDuration(
                        current != null
                            ? state.timeToCurrentPrayerEnd
                            : state.timeToNextPrayer,
                      ),
                      style: const TextStyle(
                        fontSize: 26,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<DateTime>(
            valueListenable: state.clockTick,
            builder: (_, _, _) {
              final sky = state.skyPosition;
              final left = sky.isDay ? sch.sunrise : sch.iftar;
              final right = sky.isDay ? sch.iftar : sch.sunrise;
              Widget end(IconData icon, DateTime t) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 14, color: soft),
                      const SizedBox(width: 4),
                      Text(
                        s.formatTimeShort(t),
                        style: TextStyle(fontSize: 11.5, color: soft),
                      ),
                    ],
                  );
              return Column(
                children: [
                  ExcludeSemantics(
                    child: SizedBox(
                      width: double.infinity,
                      height: 62,
                      child: CustomPaint(
                        painter: _SkyArcPainter(t: sky.t, isDay: sky.isDay),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      end(
                        sky.isDay
                            ? Icons.wb_twilight_rounded
                            : Icons.nights_stay_outlined,
                        left,
                      ),
                      end(
                        sky.isDay
                            ? Icons.nights_stay_outlined
                            : Icons.wb_twilight_rounded,
                        right,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final (i, (label, time, gold)) in [
                if (jamat != null)
                  (
                    jamatPassed ? '${s.jamat} ✓' : s.jamat,
                    jamat,
                    !jamatPassed,
                  ),
                (s.sehriEnds, sch.sehriEnds, false),
                (s.iftar, sch.iftar, false),
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: soft),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            s.formatTime(time),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: gold ? WaqtColors.heroGold : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Sun by day, moon by night, travelling from left to right along an arc.
class _SkyArcPainter extends CustomPainter {
  final double t;
  final bool isDay;

  const _SkyArcPainter({required this.t, required this.isDay});

  @override
  void paint(Canvas canvas, Size size) {
    const margin = 12.0;
    final base = size.height - 2;
    final rise = base - margin;
    Offset at(double x) => Offset(
          margin + (size.width - 2 * margin) * x,
          base - rise * math.sin(math.pi * x),
        );
    Path arc(double to) {
      final path = Path()..moveTo(at(0).dx, at(0).dy);
      for (var i = 1; i <= 48; i++) {
        final p = at(to * i / 48);
        path.lineTo(p.dx, p.dy);
      }
      return path;
    }

    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    canvas.drawPath(
      arc(1),
      stroke..color = Colors.white.withValues(alpha: 0.24),
    );
    final body = isDay ? WaqtColors.heroGold : const Color(0xFFDDE6FF);
    canvas.drawPath(
      arc(t),
      stroke
        ..color = body
        ..strokeWidth = 2.5,
    );

    final c = at(t);
    canvas.drawCircle(
      c,
      22,
      Paint()
        ..shader = RadialGradient(
          colors: [body.withValues(alpha: 0.55), body.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: c, radius: 22)),
    );
    if (isDay) {
      canvas.drawCircle(c, 8, Paint()..color = body);
    } else {
      final disc = Path()..addOval(Rect.fromCircle(center: c, radius: 8.5));
      final bite = Path()
        ..addOval(
          Rect.fromCircle(center: c + const Offset(4.5, -3), radius: 7.5),
        );
      canvas.drawPath(
        Path.combine(PathOperation.difference, disc, bite),
        Paint()..color = body,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SkyArcPainter old) =>
      // Seconds move the sun by far less than a pixel.
      (old.t - t).abs() > 0.001 || old.isDay != isDay;
}
