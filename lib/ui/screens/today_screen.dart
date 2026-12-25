import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/daily_aml_card.dart';
import '../widgets/location_picker_sheet.dart';
import '../widgets/share_card_sheet.dart';
import 'tasbih_screen.dart';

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
    NotificationSoundMode selectedSound = state.soundModeFor(item.type);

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
                      showSelectedIcon: false,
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
                  const SizedBox(height: 14),
                  Text(
                    s.alertSoundLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      NotificationSoundMode.silent,
                      NotificationSoundMode.system,
                      NotificationSoundMode.azanChime,
                      NotificationSoundMode.shortAzan,
                    ].map((m) {
                      final selected = selectedSound == m;
                      return ChoiceChip(
                        label: Text(
                          s.soundLabel(m),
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
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) =>
                            setModalState(() => selectedSound = m),
                      );
                    }).toList(),
                  ),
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
                            state.setPrayerSoundMode(item.type, selectedSound);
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

    final dateLine =
        '${s.formatHijri(sch.hijriDay, sch.hijriMonth, sch.hijriYear)} • ${s.formatGregorian(sch.date)}';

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
          // Minimal Header Bar
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                                  size: 18,
                                  color: primary,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    state.location.displayName(s.isBn),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dateLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.toggleLanguage();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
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

          // Calm Hero Card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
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
                        if (isMakruhNow)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0B462)
                                  .withValues(alpha: 0.24),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              s.makruhBadgeShort,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF3CF87),
                              ),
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
                    const SizedBox(height: 14),
                    Divider(
                      color: Colors.white.withValues(alpha: 0.14),
                      height: 1,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (heroJamat != null)
                          Text(
                            '${s.jamat} ${isHeroJamatPassed ? '✓ ${s.formatTimeShort(heroJamat)}' : s.formatTime(heroJamat)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isHeroJamatPassed
                                  ? Colors.white.withValues(alpha: 0.68)
                                  : (isDark
                                      ? WaqtColors.darkGold
                                      : const Color(0xFFF3CF87)),
                            ),
                          ),
                        Text(
                          '${s.sehriEnds} ${s.formatTime(sch.sehriEnds)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        Text(
                          '${s.iftar} ${s.formatTime(sch.iftar)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                s.todaySchedule,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          // 5 Airy Prayer Rows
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

          // Single Compact Sun & Makruh Summary Card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          Text(
                            '${s.sunrise} ${s.formatTime(sch.sunrise)}',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          Text(
                            '${s.duha} ${s.formatTime(sch.duhaStart)}',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                          Text(
                            '${s.tahajjud} ${s.formatTime(sch.tahajjudTime)}',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.circle,
                              size: 7,
                              color: gold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${s.makruhTimes}: ${s.formatTimeRange(sch.makruh.sunriseStart, sch.makruh.sunriseEnd)}, ${s.formatTimeRange(sch.makruh.zawalStart, sch.makruh.zawalEnd)}, ${s.formatTimeRange(sch.makruh.sunsetStart, sch.makruh.sunsetEnd)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: muted,
                                height: 1.35,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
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

          // Friday-only subtle Jumu'ah Sunnah Checklist
          if (isFriday)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              sliver: SliverToBoxAdapter(
                child: _JumuahChecklistCard(
                  state: state,
                  primary: primary,
                  gold: gold,
                  muted: muted,
                ),
              ),
            ),

          // Daily Aml 5-circle progress card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            sliver: SliverToBoxAdapter(
              child: DailyAmlCard(state: state),
            ),
          ),

          // Today's Reflection (Daily Quran Ayah | Daily Dhikr)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverToBoxAdapter(
              child: _DailyReflectionCard(
                state: state,
                primary: primary,
                gold: gold,
                muted: muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JumuahChecklistCard extends StatelessWidget {
  final AppState state;
  final Color primary;
  final Color gold;
  final Color muted;

  const _JumuahChecklistCard({
    required this.state,
    required this.primary,
    required this.gold,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final date = state.schedule.date;
    final items = <({String id, String label})>[
      (id: 'ghusl', label: s.jumuahGhusl),
      (id: 'kahf', label: s.jumuahKahf),
      (id: 'durood', label: s.jumuahDurood),
      (id: 'early', label: s.jumuahEarly),
      (id: 'miswak', label: s.jumuahMiswak),
    ];
    final doneCount = state.jumuahDoneCount(
      date,
      items.map((e) => e.id).toList(),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified_rounded, size: 18, color: gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.jumuahChecklistTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${s.formatDigits('$doneCount')}/${s.formatDigits('${items.length}')}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: doneCount == items.length ? primary : gold,
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            const SizedBox(height: 6),
            for (final item in items)
              Builder(builder: (_) {
                final checked = state.isJumuahItemDone(date, item.id);
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    state.toggleJumuahItem(date, item.id);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(
                          checked
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 19,
                          color:
                              checked ? primary : muted.withValues(alpha: 0.55),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 13,
                              color: checked ? muted : null,
                              decoration: checked
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

enum _ReflectionTab { ayah, dhikr }

class _DailyReflectionCard extends StatefulWidget {
  final AppState state;
  final Color primary;
  final Color gold;
  final Color muted;

  const _DailyReflectionCard({
    required this.state,
    required this.primary,
    required this.gold,
    required this.muted,
  });

  @override
  State<_DailyReflectionCard> createState() => _DailyReflectionCardState();
}

class _DailyReflectionCardState extends State<_DailyReflectionCard> {
  _ReflectionTab _tab = _ReflectionTab.ayah;

  void _copyCurrent() {
    final s = widget.state.s;
    final String text;
    if (_tab == _ReflectionTab.ayah) {
      final ayah = widget.state.todayAyah;
      text =
          '${ayah.arabic}\n\n${ayah.translit(s.isBn)}\n\n${ayah.meaning(s.isBn)}\n(${ayah.surah(s.isBn)} ${s.formatDigits(ayah.ayahRef)})';
    } else {
      final dhikr = widget.state.todayDhikr;
      text =
          '${dhikr.arabic}\n\n${dhikr.translit(s.isBn)}\n\n${dhikr.meaning(s.isBn)}\n${dhikr.virtue(s.isBn)}\n(${dhikr.reference})';
    }
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(s.copied),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final isAyah = _tab == _ReflectionTab.ayah;
    final ayah = widget.state.todayAyah;
    final dhikr = widget.state.todayDhikr;
    final canCycle = isAyah
        ? widget.state.dailyAyahs.length > 1
        : widget.state.dailyDhikr.length > 1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isAyah ? Icons.auto_stories_rounded : Icons.spa_rounded,
                  size: 18,
                  color: widget.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    s.todaysReflection,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (canCycle) ...[
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    tooltip: s.previous,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      if (isAyah) {
                        widget.state.cycleAyah(-1);
                      } else {
                        widget.state.cycleDhikr(-1);
                      }
                    },
                    icon: Icon(
                      Icons.chevron_left_rounded,
                      size: 20,
                      color: widget.muted,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    tooltip: s.nextItem,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      if (isAyah) {
                        widget.state.cycleAyah(1);
                      } else {
                        widget.state.cycleDhikr(1);
                      }
                    },
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: widget.muted,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<_ReflectionTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _ReflectionTab.ayah,
                    label: Text(
                      s.dailyAyah,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                  ButtonSegment(
                    value: _ReflectionTab.dhikr,
                    label: Text(
                      s.dailyDhikr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (sel) {
                  HapticFeedback.selectionClick();
                  setState(() => _tab = sel.first);
                },
              ),
            ),
            const SizedBox(height: 14),
            Text(
              isAyah ? ayah.arabic : dhikr.arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: WaqtTheme.arabicStyle(
                fontSize: widget.state.duaArabicSize,
                height: 1.85,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isAyah ? ayah.translit(s.isBn) : dhikr.translit(s.isBn),
              style: TextStyle(
                fontSize: 12.5,
                fontStyle: s.isBn ? FontStyle.normal : FontStyle.italic,
                color: widget.muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAyah ? ayah.meaning(s.isBn) : dhikr.meaning(s.isBn),
              style: const TextStyle(fontSize: 13.5, height: 1.5),
            ),
            if (!isAyah) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: widget.gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  dhikr.virtue(s.isBn),
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.gold,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  isAyah
                      ? '${ayah.surah(s.isBn)} • ${s.formatDigits(ayah.ayahRef)}'
                      : '${dhikr.reference} • ${s.recommendedCount}: ${s.formatDigits('${dhikr.targetCount}')}${s.times}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: widget.primary,
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () => showShareCardSheet(
                        context,
                        state: widget.state,
                        heading: isAyah ? s.dailyAyah : s.dailyDhikr,
                        arabic: isAyah ? ayah.arabic : dhikr.arabic,
                        transliteration: isAyah
                            ? ayah.translit(s.isBn)
                            : dhikr.translit(s.isBn),
                        meaning: isAyah
                            ? ayah.meaning(s.isBn)
                            : dhikr.meaning(s.isBn),
                        reference: isAyah
                            ? '${ayah.surah(s.isBn)} ${s.formatDigits(ayah.ayahRef)}'
                            : dhikr.reference,
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.ios_share_rounded, size: 15),
                      label: Text(
                        s.shareCard,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _copyCurrent,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: Text(
                        s.copy,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    if (!isAyah)
                      FilledButton.tonalIcon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ListenableBuilder(
                                listenable: widget.state,
                                builder: (_, _) => TasbihScreen(
                                  state: widget.state,
                                  initialDhikr: dhikr,
                                ),
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                        ),
                        icon: const Icon(Icons.touch_app_rounded, size: 15),
                        label: Text(
                          s.countInTasbih,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: highlighted
              ? primary.withValues(alpha: 0.09)
              : Colors.transparent,
        ),
        child: Row(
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
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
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
                  if (item.jamatTime != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      '${s.jamat} ${s.formatTime(item.jamatTime!)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              s.formatTime(item.startTime),
              style: TextStyle(
                fontSize: 14,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
                color: highlighted ? primary : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 2),
            IconButton(
              onPressed: onToggleBell,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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
      ),
    );
  }
}
