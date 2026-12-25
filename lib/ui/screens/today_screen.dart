import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/location_picker_sheet.dart';

class TodayScreen extends StatelessWidget {
  final AppState state;

  const TodayScreen({super.key, required this.state});

  IconData _prayerIcon(PrayerType type) {
    return switch (type) {
      PrayerType.fajr => Icons.wb_twilight_rounded,
      PrayerType.dhuhr => Icons.wb_sunny_rounded,
      PrayerType.asr => Icons.light_mode_rounded,
      PrayerType.maghrib => Icons.nights_stay_rounded,
      PrayerType.isha => Icons.bedtime_rounded,
    };
  }

  IconData _themeIcon(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.system => Icons.brightness_medium_rounded,
      AppThemePreference.amoled => Icons.dark_mode_rounded,
      AppThemePreference.light => Icons.light_mode_rounded,
    };
  }

  Future<void> _showWaqtDetailsSheet(
    BuildContext context,
    PrayerItem item,
  ) async {
    final s = state.s;
    final isFriday = state.schedule.date.weekday == DateTime.friday;
    final isFridayJumuah = isFriday && item.type == PrayerType.dhuhr;
    final existing = state.jamatConfigFor(item.type, isFriday: isFriday);

    JamatMode mode = existing.mode;
    int offsetMin = existing.offsetMinutes.clamp(0, 60);
    TimeOfDay fixedTime = TimeOfDay(
      hour: existing.fixedHour,
      minute: existing.fixedMinute,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final primary =
                isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
            final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
            final muted =
                isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

            final previewConfig = JamatConfig(
              mode: mode,
              offsetMinutes: offsetMin,
              fixedHour: fixedTime.hour,
              fixedMinute: fixedTime.minute,
            );
            final previewTime = previewConfig.resolve(item.startTime);
            final validationError =
                state.engine.validateJamat(item, previewConfig);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                20 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_prayerIcon(item.type), color: primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.prayerName(item.type, isFriday: isFriday),
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              s.waqtDetailsTitle,
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Timeline Summary (Start / Jam'at / End)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF141E1B)
                          : const Color(0xFFF1EFE8),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _SheetStat(
                                label: s.startsLabel,
                                value: s.formatTime(item.startTime),
                                valueColor: primary,
                                muted: muted,
                              ),
                            ),
                            Expanded(
                              child: _SheetStat(
                                label: s.jamat,
                                value: previewTime != null
                                    ? s.formatTime(previewTime)
                                    : s.off,
                                valueColor: gold,
                                muted: muted,
                              ),
                            ),
                            Expanded(
                              child: _SheetStat(
                                label: s.endsLabel,
                                value: s.formatTime(item.endTime),
                                muted: muted,
                              ),
                            ),
                          ],
                        ),
                        if (item.recommendedEnd != null) ...[
                          const SizedBox(height: 10),
                          Divider(color: muted.withValues(alpha: 0.2)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                s.islamicMidnight,
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                              Text(
                                s.formatTime(item.recommendedEnd!),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Per-Waqt Forbidden (Makruh) Window Note
                  if (item.hasMakruh) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: gold.withValues(alpha: 0.35)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.block_rounded, size: 15, color: gold),
                              const SizedBox(width: 6),
                              Text(
                                '${s.makruhLabelFor(item.type)}: ${s.formatTimeRange(item.makruhStart!, item.makruhEnd!)}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: gold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.makruhRelationText(item.type),
                            style: const TextStyle(fontSize: 12, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  // Jam'at Editor Section
                  Text(
                    s.editJamatTitle,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (isFridayJumuah) ...[
                    const SizedBox(height: 3),
                    Text(
                      s.fridayJumuahNote,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<JamatMode>(
                      segments: [
                        ButtonSegment(
                          value: JamatMode.offset,
                          label: Text(
                            s.jamatModeOffset,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        ButtonSegment(
                          value: JamatMode.fixed,
                          label: Text(
                            s.jamatModeFixed,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        ButtonSegment(
                          value: JamatMode.off,
                          label: Text(
                            s.jamatModeOff,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                      selected: {mode},
                      onSelectionChanged: (sel) =>
                          setModalState(() => mode = sel.first),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (mode == JamatMode.offset) ...[
                    Text(
                      '${s.jamatOffsetLabel}: +${s.formatDigits('$offsetMin')} ${s.minutesShort}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Slider(
                      value: offsetMin.toDouble(),
                      min: 0,
                      max: 60,
                      divisions: 60,
                      label: '+$offsetMin ${s.minutesShort}',
                      onChanged: (v) =>
                          setModalState(() => offsetMin = v.round()),
                    ),
                  ] else if (mode == JamatMode.fixed) ...[
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: ctx,
                            initialTime: fixedTime,
                          );
                          if (picked != null) {
                            setModalState(() => fixedTime = picked);
                          }
                        },
                        icon: const Icon(Icons.access_time_rounded),
                        label: Text(s.pickFixedTime),
                      ),
                    ),
                    if (validationError != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          validationError == JamatValidationError.beforeStart
                              ? s.jamatWarnBeforeStart
                              : s.jamatWarnAfterEnd,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? const Color(0xFFFFB74D)
                                : const Color(0xFF9C4D00),
                          ),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text(s.cancel),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            state.setJamatConfig(
                              item.type,
                              previewConfig,
                              isFridayJumuah: isFridayJumuah,
                            );
                            Navigator.of(ctx).pop();
                          },
                          child: Text(s.save),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final sch = state.schedule;
    final isFriday = sch.date.weekday == DateTime.friday;
    final currentType = sch.currentPrayerType;
    final currentItem = currentType == null
        ? null
        : sch.prayers.firstWhere((p) => p.type == currentType);
    final hasCurrent = currentItem != null;

    final heroHeader = hasCurrent ? s.currentWaqt : s.nextPrayer;
    final heroTitle = s.prayerName(
      hasCurrent ? currentItem.type : sch.nextPrayerType,
      isFriday: isFriday,
    );
    final heroRange = hasCurrent
        ? s.formatTimeRange(currentItem.startTime, currentItem.endTime)
        : s.formatTime(sch.nextPrayerTime);
    final heroCountdownLabel = hasCurrent ? s.endsIn : s.startsIn;

    final locNow = state.currentLocationNow;
    final isMakruhNow = state.isMakruhNow;
    final heroJamat = hasCurrent
        ? (currentItem.jamatTime ?? sch.nextJamatTime)
        : sch.nextJamatTime;
    final isHeroJamatPassed = hasCurrent &&
        currentItem.jamatTime != null &&
        !locNow.isBefore(currentItem.jamatTime!);

    final banglaDate = state.banglaDate;
    final dateLine = state.showBanglaDate
        ? '${s.formatHijri(sch.hijriDay, sch.hijriMonth, sch.hijriYear)} • ${s.formatBanglaDate(banglaDate.day, banglaDate.month, banglaDate.year)} • ${s.formatGregorian(sch.date)}'
        : '${s.formatHijri(sch.hijriDay, sch.hijriMonth, sch.hijriYear)} • ${s.formatGregorian(sch.date)}';

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;
    final surface = isDark ? WaqtColors.darkSurface : WaqtColors.lightSurface;
    final border = isDark ? WaqtColors.darkBorder : WaqtColors.lightBorder;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          // Top Header Bar
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => showLocationPickerSheet(context, state),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 16,
                                  color: primary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    state.location.displayName(s.isBn),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 1),
                            Text(
                              dateLine,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.25,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Quick theme switcher with clear tooltip/toast
                  Tooltip(
                    message: s.themeLabel(state.themePreference),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        final next = await state.cycleTheme();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(state.s.themeLabel(next)),
                                duration: const Duration(milliseconds: 1400),
                              ),
                            );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: border),
                        ),
                        child: Icon(
                          _themeIcon(state.themePreference),
                          size: 16,
                          color: muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.toggleLanguage();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: border),
                      ),
                      child: Text(
                        s.isBn ? 'EN' : 'বাংলা',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Hero Card (only countdown + progress rebuild each second!)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(16),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          heroHeader,
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                        // Live Active / Makruh Status Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isMakruhNow
                                ? const Color(0xFFE0B462).withValues(alpha: 0.24)
                                : Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isMakruhNow
                                      ? const Color(0xFFF3CF87)
                                      : const Color(0xFF4CE0B8),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                isMakruhNow
                                    ? s.makruhBadgeShort
                                    : s.statusActive,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: isMakruhNow
                                      ? const Color(0xFFF3CF87)
                                      : Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                heroTitle,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                heroRange,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.88),
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Scoped 1-second ticker rebuild
                        ValueListenableBuilder<DateTime>(
                          valueListenable: state.clockTick,
                          builder: (context, _, _) {
                            final remaining = hasCurrent
                                ? state.timeToCurrentPrayerEnd
                                : state.timeToNextPrayer;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  heroCountdownLabel,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: Colors.white.withValues(alpha: 0.72),
                                  ),
                                ),
                                Text(
                                  s.formatDuration(remaining),
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                    if (hasCurrent) ...[
                      const SizedBox(height: 10),
                      ValueListenableBuilder<DateTime>(
                        valueListenable: state.clockTick,
                        builder: (context, _, _) {
                          final progress = state.currentWaqtProgress ?? 0.0;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.16),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark
                                    ? WaqtColors.darkGold
                                    : const Color(0xFFF3CF87),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _HeroStat(
                              label: s.sehriEnds,
                              value: s.formatTime(sch.sehriEnds),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 22,
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                          Expanded(
                            child: _HeroStat(
                              label: s.iftar,
                              value: s.formatTime(sch.iftar),
                            ),
                          ),
                          if (heroJamat != null) ...[
                            Container(
                              width: 1,
                              height: 22,
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                            Expanded(
                              child: _HeroStat(
                                label: isHeroJamatPassed
                                    ? '${s.jamat} (${s.jamatPassed})'
                                    : s.jamat,
                                value: isHeroJamatPassed
                                    ? '✓ ${s.formatTimeShort(heroJamat)}'
                                    : s.formatTime(heroJamat),
                                accent: isHeroJamatPassed
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : (isDark
                                        ? WaqtColors.darkGold
                                        : const Color(0xFFF3CF87)),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (hasCurrent) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${s.nextLabel}: ${s.prayerName(sch.nextPrayerType, isFriday: isFriday)} • ${s.formatTime(sch.nextPrayerTime)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Dismissible OS Notification Permission Banner
          if (state.showNotificationBanner)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: primary.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          size: 18, color: primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.notifDisabledBanner,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                      TextButton(
                        onPressed: () => state.requestNotificationPermissions(),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          s.enableAction,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: Icon(Icons.close_rounded, size: 16, color: muted),
                        onPressed: state.dismissNotificationBanner,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (isMakruhNow)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gold.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: gold, size: 17),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.makruhNow,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Section header
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Text(
                    s.todaySchedule,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.tapToSetJamat,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(fontSize: 11, color: muted),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 5 Daily Prayer Rows (Start + End + Per-Waqt Makruh chip)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: Column(
                  children: [
                    for (var i = 0; i < sch.prayers.length; i++) ...[
                      if (i > 0) const Divider(),
                      _PrayerRow(
                        item: sch.prayers[i],
                        hasCurrentPrayer: hasCurrent,
                        icon: _prayerIcon(sch.prayers[i].type),
                        primary: primary,
                        gold: gold,
                        muted: muted,
                        state: state,
                        onTap: () =>
                            _showWaqtDetailsSheet(context, sch.prayers[i]),
                        onToggleBell: () {
                          HapticFeedback.selectionClick();
                          state.toggleReminder(sch.prayers[i].type);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Additional times (Sunrise, Duha, Tahajjud)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
            sliver: SliverToBoxAdapter(
              child: Text(
                s.otherTimes,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _MiniTimeCard(
                      label: s.sunrise,
                      value: s.formatTime(sch.sunrise),
                      caption: s.makruhBadgeShort,
                      icon: Icons.wb_sunny_outlined,
                      muted: muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniTimeCard(
                      label: s.duha,
                      value: s.formatTime(sch.duhaStart),
                      caption: s.afterSunrise,
                      icon: Icons.brightness_high_rounded,
                      muted: muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniTimeCard(
                      label: s.tahajjud,
                      value: s.formatTime(sch.tahajjudTime),
                      caption: s.lastThird,
                      icon: Icons.dark_mode_outlined,
                      muted: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Forbidden (Makruh) Windows Summary with explicit AM/PM
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.block_rounded, size: 14, color: gold),
                          const SizedBox(width: 6),
                          Text(
                            s.makruhTimes,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: _MakruhSlot(
                              label: s.makruhSunrise,
                              range: s.formatTimeRange(
                                sch.makruh.sunriseStart,
                                sch.makruh.sunriseEnd,
                              ),
                              muted: muted,
                            ),
                          ),
                          Expanded(
                            child: _MakruhSlot(
                              label: s.makruhZawal,
                              range: s.formatTimeRange(
                                sch.makruh.zawalStart,
                                sch.makruh.zawalEnd,
                              ),
                              muted: muted,
                            ),
                          ),
                          Expanded(
                            child: _MakruhSlot(
                              label: s.makruhSunset,
                              range: s.formatTimeRange(
                                sch.makruh.sunsetStart,
                                sch.makruh.sunsetEnd,
                              ),
                              muted: muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? accent;

  const _HeroStat({
    required this.label,
    required this.value,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: accent ?? Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _SheetStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final Color muted;

  const _SheetStat({
    required this.label,
    required this.value,
    this.valueColor,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: muted)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  final PrayerItem item;
  final bool hasCurrentPrayer;
  final IconData icon;
  final Color primary;
  final Color gold;
  final Color muted;
  final AppState state;
  final VoidCallback onTap;
  final VoidCallback onToggleBell;

  const _PrayerRow({
    required this.item,
    required this.hasCurrentPrayer,
    required this.icon,
    required this.primary,
    required this.gold,
    required this.muted,
    required this.state,
    required this.onTap,
    required this.onToggleBell,
  });

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final highlighted = item.isCurrent || (!hasCurrentPrayer && item.isNext);
    final isFriday = state.schedule.date.weekday == DateTime.friday;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: highlighted
              ? primary.withValues(alpha: 0.09)
              : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: highlighted
                        ? primary.withValues(alpha: 0.16)
                        : muted.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: highlighted ? primary : muted,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        s.prayerName(item.type, isFriday: isFriday),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              highlighted ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                      if (item.isCurrent)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            s.nowActive,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      s.formatTime(item.startTime),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            highlighted ? FontWeight.w700 : FontWeight.w600,
                        color: highlighted ? primary : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      '${s.endsLabel} ${s.formatTime(item.endTime)}',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: onToggleBell,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.only(left: 4),
                  constraints:
                      const BoxConstraints(minWidth: 34, minHeight: 34),
                  tooltip: item.reminderEnabled ? s.reminderOn : s.reminderOff,
                  icon: Icon(
                    item.reminderEnabled
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_off_outlined,
                    size: 19,
                    color: item.reminderEnabled
                        ? primary
                        : muted.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
            if (item.jamatTime != null || item.hasMakruh) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 45),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (item.jamatTime != null)
                      Text(
                        '${s.jamat}: ${s.formatTime(item.jamatTime!)} ✎',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: gold,
                        ),
                      ),
                    if (item.hasMakruh)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: gold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${s.makruhLabelFor(item.type)} ${s.formatTimeRange(item.makruhStart!, item.makruhEnd!)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: gold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniTimeCard extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color muted;

  const _MiniTimeCard({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          children: [
            Icon(icon, size: 16, color: muted),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: muted),
            ),
            const SizedBox(height: 1),
            Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 9.5, color: muted.withValues(alpha: 0.85)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MakruhSlot extends StatelessWidget {
  final String label;
  final String range;
  final Color muted;

  const _MakruhSlot({
    required this.label,
    required this.range,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10, color: muted),
        ),
        const SizedBox(height: 1),
        Text(
          range,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
