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
      AppThemePreference.system => Icons.brightness_auto_rounded,
      AppThemePreference.amoled => Icons.dark_mode_rounded,
      AppThemePreference.light => Icons.light_mode_rounded,
    };
  }

  Future<void> _showJamatEditor(BuildContext context, PrayerItem item) async {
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final previewConfig = JamatConfig(
              mode: mode,
              offsetMinutes: offsetMin,
              fixedHour: fixedTime.hour,
              fixedMinute: fixedTime.minute,
            );
            final previewTime = previewConfig.resolve(item.startTime);

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _prayerIcon(item.type),
                          color: Theme.of(ctx).colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${s.prayerName(item.type, isFriday: isFriday)} — ${s.editJamatTitle}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (isFridayJumuah) ...[
                      const SizedBox(height: 6),
                      Text(
                        s.fridayJumuahNote,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(ctx).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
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
                    const SizedBox(height: 16),
                    if (mode == JamatMode.offset) ...[
                      Text(
                        '${s.jamatOffsetLabel}: +${s.formatDigits('$offsetMin')} ${s.minutesShort}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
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
                      const SizedBox(height: 8),
                    ],
                    if (previewTime != null)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(ctx)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${s.jamat}: ${s.formatTime(previewTime)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(ctx).colorScheme.primary,
                            ),
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Text(
                            '${s.jamat}: ${s.off}',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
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
    final heroSubtitle = hasCurrent
        ? '${s.formatTime(currentItem.startTime)} • ${s.nextLabel}: ${s.prayerName(sch.nextPrayerType, isFriday: isFriday)} (${s.formatTime(sch.nextPrayerTime)})'
        : s.formatTime(sch.nextPrayerTime);
    final heroCountdownLabel = hasCurrent ? s.endsIn : s.startsIn;
    final heroCountdown =
        hasCurrent ? state.timeToCurrentPrayerEnd : state.timeToNextPrayer;
    final heroJamat = hasCurrent
        ? (currentItem.jamatTime ?? sch.nextJamatTime)
        : sch.nextJamatTime;
    final waqtProgress = state.currentWaqtProgress;

    final locNow = state.engine.locationNow(state.location);
    final isMakruhNow = sch.makruh.isMakruhAt(locNow);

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
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => showLocationPickerSheet(context, state),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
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
                            const SizedBox(height: 2),
                            Text(
                              dateLine,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Quick theme switcher
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      state.cycleTheme();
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
                  const SizedBox(width: 6),
                  // Instant EN / বাংলা toggle chip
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

          // Hero Countdown Card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.offline_bolt_rounded,
                                size: 12,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                s.offlineBadge,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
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
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                heroSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              heroCountdownLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            Text(
                              s.formatDuration(heroCountdown),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (waqtProgress != null) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: waqtProgress,
                          minHeight: 4,
                          backgroundColor: Colors.white.withValues(alpha: 0.16),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDark
                                ? WaqtColors.darkGold
                                : const Color(0xFFF3CF87),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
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
                            height: 24,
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
                              height: 24,
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                            Expanded(
                              child: _HeroStat(
                                label: s.jamat,
                                value: s.formatTime(heroJamat),
                                accent: isDark
                                    ? WaqtColors.darkGold
                                    : const Color(0xFFF3CF87),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          if (isMakruhNow)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gold.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: gold, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.makruhNow,
                          style: TextStyle(
                            fontSize: 12.5,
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
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.todaySchedule,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    s.tapToSetJamat,
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ),
            ),
          ),

          // 5 Daily Prayer Rows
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
                        onTap: () => _showJamatEditor(context, sch.prayers[i]),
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
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            sliver: SliverToBoxAdapter(
              child: Text(
                s.otherTimes,
                style: const TextStyle(
                  fontSize: 15,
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
                      icon: Icons.wb_sunny_outlined,
                      muted: muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniTimeCard(
                      label: s.duha,
                      value: s.formatTime(sch.duhaStart),
                      icon: Icons.brightness_high_rounded,
                      muted: muted,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MiniTimeCard(
                      label: s.tahajjud,
                      value: s.formatTime(sch.tahajjudTime),
                      icon: Icons.dark_mode_outlined,
                      muted: muted,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Forbidden (Makruh) Windows
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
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
                      Row(
                        children: [
                          Icon(Icons.block_rounded, size: 15, color: gold),
                          const SizedBox(width: 6),
                          Text(
                            s.makruhTimes,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _MakruhSlot(
                              label: s.makruhSunrise,
                              range:
                                  '${s.formatTimeShort(sch.makruh.sunriseStart)}–${s.formatTimeShort(sch.makruh.sunriseEnd)}',
                              muted: muted,
                            ),
                          ),
                          Expanded(
                            child: _MakruhSlot(
                              label: s.makruhZawal,
                              range:
                                  '${s.formatTimeShort(sch.makruh.zawalStart)}–${s.formatTimeShort(sch.makruh.zawalEnd)}',
                              muted: muted,
                            ),
                          ),
                          Expanded(
                            child: _MakruhSlot(
                              label: s.makruhSunset,
                              range:
                                  '${s.formatTimeShort(sch.makruh.sunsetStart)}–${s.formatTimeShort(sch.makruh.sunsetEnd)}',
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
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: accent ?? Colors.white,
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
    final highlighted =
        item.isCurrent || (!hasCurrentPrayer && item.isNext);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        s.prayerName(
                          item.type,
                          isFriday:
                              state.schedule.date.weekday == DateTime.friday,
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              highlighted ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                      if (item.isCurrent) ...[
                        const SizedBox(width: 6),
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
                    ],
                  ),
                  if (item.jamatTime != null)
                    Text(
                      '${s.jamat}: ${s.formatTime(item.jamatTime!)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: gold,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              s.formatTime(item.startTime),
              style: TextStyle(
                fontSize: 15,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w600,
                color: highlighted ? primary : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: onToggleBell,
              visualDensity: VisualDensity.compact,
              tooltip: item.reminderEnabled ? s.reminderOn : s.reminderOff,
              icon: Icon(
                item.reminderEnabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                size: 20,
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

class _MiniTimeCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color muted;

  const _MiniTimeCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Icon(icon, size: 17, color: muted),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: muted),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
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
          style: TextStyle(fontSize: 10.5, color: muted),
        ),
        const SizedBox(height: 2),
        Text(
          range,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
