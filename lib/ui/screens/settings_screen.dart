import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/glass.dart';
import '../widgets/backup_section.dart';
import '../widgets/location_picker_sheet.dart';

class SettingsScreen extends StatelessWidget {
  static const String _developerName = 'Mohammad Shah Alam';
  static const String _developerFacebookUrl =
      'https://www.facebook.com/shahalam.roven';

  final AppState state;

  const SettingsScreen({super.key, required this.state});

  Future<void> _openDeveloperProfile(BuildContext context) async {
    final s = state.s;
    final uri = Uri.parse(_developerFacebookUrl);
    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      launched = false;
    }
    if (!launched) {
      await Clipboard.setData(
        const ClipboardData(text: _developerFacebookUrl),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(s.linkCopiedFallback)),
          );
      }
    }
  }

  Future<void> _pickMethod(BuildContext context) async {
    final s = state.s;
    await showGlassSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                s.calcMethod,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ...WaqtCalcMethod.values.map((m) {
              final selected = state.calcMethod == m;
              return ListTile(
                title: Text(s.methodLabel(m)),
                trailing: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: Theme.of(ctx).colorScheme.primary,
                      )
                    : null,
                onTap: () {
                  state.setCalcMethod(m);
                  Navigator.of(ctx).pop();
                },
              );
            }),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final sNow = state.s;
        return Scaffold(
          appBar: GlassAppBar(title: Text(sNow.settings)),
          extendBodyBehindAppBar: true,
          body: ListView(
            padding: pagePadding(context, top: 4, bottom: 32),
            children: [
              _SectionTitle(label: sNow.sectionPrayer, muted: muted),
              GlassCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.location_on_outlined, color: primary),
                      title: Text(sNow.location),
                      subtitle: Text(
                        state.location.displayName(sNow.isBn),
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showLocationPickerSheet(context, state),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.calculate_outlined, color: primary),
                      title: Text(sNow.calcMethod),
                      subtitle: Text(
                        sNow.methodLabel(state.calcMethod),
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickMethod(context),
                    ),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sNow.asrMadhab,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<AsrMadhab>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: AsrMadhab.hanafi,
                                  label: Text(
                                    sNow.hanafi,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                ButtonSegment(
                                  value: AsrMadhab.shafi,
                                  label: Text(
                                    sNow.shafi,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                              selected: {state.madhab},
                              onSelectionChanged: (sel) =>
                                  state.setMadhab(sel.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.calendar_month_outlined,
                        color: primary,
                      ),
                      title: Text(sNow.hijriAdjustment),
                      subtitle: Text(
                        '${state.hijriOffsetDays >= 0 ? '+' : ''}${sNow.formatDigits('${state.hijriOffsetDays}')} ${sNow.days}',
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: state.hijriOffsetDays > -2
                                ? () => state
                                    .setHijriOffset(state.hijriOffsetDays - 1)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          IconButton(
                            onPressed: state.hijriOffsetDays < 2
                                ? () => state
                                    .setHijriOffset(state.hijriOffsetDays + 1)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              _SectionTitle(label: sNow.sectionReminders, muted: muted),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sNow.notifSound,
                        style: const TextStyle(
                          fontSize: 13.5,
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
                          final selected = state.soundMode == m;
                          return ChoiceChip(
                            label: Text(
                              sNow.soundLabel(m),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : null,
                              ),
                            ),
                            selected: selected,
                            selectedColor: primary,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => state.setSoundMode(m),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        sNow.preJamatReminder,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<int>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: 0,
                              label: Text(sNow.off),
                            ),
                            ButtonSegment(
                              value: 5,
                              label: Text(
                                '${sNow.formatDigits('5')} ${sNow.minutesShort}',
                              ),
                            ),
                            ButtonSegment(
                              value: 10,
                              label: Text(
                                '${sNow.formatDigits('10')} ${sNow.minutesShort}',
                              ),
                            ),
                            ButtonSegment(
                              value: 15,
                              label: Text(
                                '${sNow.formatDigits('15')} ${sNow.minutesShort}',
                              ),
                            ),
                          ],
                          selected: {state.preJamatMinutes},
                          onSelectionChanged: (sel) =>
                              state.setPreJamatMinutes(sel.first),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(sNow.sehriIftarAlerts),
                        subtitle: Text(
                          sNow.sehriIftarDesc,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        value: state.sehriIftarAlerts,
                        onChanged: state.setSehriIftarAlerts,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(sNow.ongoingWaqtLabel),
                        subtitle: Text(
                          sNow.ongoingWaqtDesc,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        value: state.ongoingWaqtNotif,
                        onChanged: state.setOngoingWaqtNotif,
                      ),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            state.canScheduleExactAlarms
                                ? Icons.alarm_on_rounded
                                : Icons.alarm_outlined,
                            size: 16,
                            color: state.canScheduleExactAlarms ? primary : gold,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              state.canScheduleExactAlarms
                                  ? sNow.exactAlarmsActive
                                  : sNow.exactAlarmsInexact,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: state.canScheduleExactAlarms
                                    ? primary
                                    : gold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sNow.scheduledAlertsCount(
                          state.scheduledNotificationsCount,
                        ),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await state.sendTestNotification();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(sNow.testNotificationSent),
                                      ),
                                    );
                                }
                              },
                              icon: const Icon(
                                Icons.notifications_none_rounded,
                                size: 18,
                              ),
                              label: Text(
                                sNow.sendTestNotification,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (!state.canScheduleExactAlarms) ...[
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () =>
                                    state.requestExactAlarmPermission(),
                                icon: const Icon(Icons.alarm_add_rounded, size: 18),
                                label: Text(
                                  sNow.allowExactAlarms,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              _SectionTitle(label: sNow.sectionAppearance, muted: muted),
              GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sNow.language,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AppLanguage>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: AppLanguage.en,
                              label: Text('English'),
                            ),
                            ButtonSegment(
                              value: AppLanguage.bn,
                              label: Text('বাংলা'),
                            ),
                          ],
                          selected: {state.language},
                          onSelectionChanged: (sel) =>
                              state.setLanguage(sel.first),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        sNow.theme,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AppThemePreference>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: AppThemePreference.system,
                              label: Text(
                                sNow.themeSystem,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ButtonSegment(
                              value: AppThemePreference.light,
                              label: Text(
                                sNow.themeLight,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ButtonSegment(
                              value: AppThemePreference.amoled,
                              label: Text(
                                sNow.themeAmoled,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          selected: {state.themePreference},
                          onSelectionChanged: (sel) =>
                              state.setThemePreference(sel.first),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        sNow.accentLabel,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final palette in AccentPalette.values)
                            Expanded(
                              child: _AccentSwatch(
                                color: isDark
                                    ? AccentColors.of(palette).dark
                                    : AccentColors.of(palette).light,
                                label: sNow.accentName(palette),
                                selected: state.accent == palette,
                                onTap: () => state.setAccent(palette),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(sNow.glassEffects),
                        subtitle: Text(
                          sNow.glassEffectsDesc,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                        value: state.glassEffects,
                        onChanged: state.setGlassEffects,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        sNow.widgetThemeLabel,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<WidgetThemeMode>(
                          showSelectedIcon: false,
                          segments: WidgetThemeMode.values.map((m) {
                            return ButtonSegment(
                              value: m,
                              label: Text(
                                sNow.widgetThemeName(m),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          selected: {state.widgetTheme},
                          onSelectionChanged: (sel) =>
                              state.setWidgetTheme(sel.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              _SectionTitle(label: sNow.sectionBackup, muted: muted),
              BackupSection(state: state),

              _SectionTitle(label: sNow.sectionReliability, muted: muted),
              GlassCard(
                child: Column(
                  children: [
                    ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      leading: Icon(Icons.battery_saver_rounded, color: gold),
                      title: Text(
                        sNow.fixDelayedAzan,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        sNow.fixDelayedAzanDesc,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(sNow.alarmTip1,
                                  style: const TextStyle(fontSize: 12.5)),
                              const SizedBox(height: 4),
                              Text(sNow.alarmTip2,
                                  style: const TextStyle(fontSize: 12.5)),
                              const SizedBox(height: 4),
                              Text(sNow.alarmTip3,
                                  style: const TextStyle(fontSize: 12.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        Icons.notifications_active_outlined,
                        color: primary,
                      ),
                      title: Text(sNow.requestPermission),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        await state.requestNotificationPermissions();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(sNow.permissionRequested),
                              ),
                            );
                        }
                      },
                    ),
                  ],
                ),
              ),

              _SectionTitle(label: sNow.sectionAbout, muted: muted),
              GlassCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.info_outline_rounded, color: primary),
                      title: Text(sNow.appName),
                      trailing: Text(
                        sNow.aboutVersion,
                        style: TextStyle(fontSize: 12.5, color: muted),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.person_outline_rounded, color: primary),
                      title: const Text(_developerName),
                      subtitle: Text(
                        '${sNow.developerLabel} • ${sNow.developerSocial}',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      trailing: Icon(
                        Icons.open_in_new_rounded,
                        size: 18,
                        color: muted,
                      ),
                      onTap: () => _openDeveloperProfile(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AccentSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration:
                      BoxDecoration(shape: BoxShape.circle, color: color),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: scheme.onPrimary,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  final Color muted;

  const _SectionTitle({required this.label, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: muted,
        ),
      ),
    );
  }
}
