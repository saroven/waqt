import 'package:material_ui/material_ui.dart';

import '../../core/models/prayer_schedule.dart';
import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import '../widgets/location_picker_sheet.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;

  const SettingsScreen({super.key, required this.state});

  Future<void> _pickMethod(BuildContext context) async {
    final s = state.s;
    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final sNow = state.s;
        return Scaffold(
          appBar: AppBar(title: Text(sNow.settings)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.location_on_outlined, color: primary),
                      title: Text(sNow.location),
                      subtitle: Text(state.location.displayName(sNow.isBn)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showLocationPickerSheet(context, state),
                    ),
                    const Divider(),
                    ListTile(
                      leading: Icon(Icons.calculate_outlined, color: primary),
                      title: Text(sNow.calcMethod),
                      subtitle: Text(sNow.methodLabel(state.calcMethod)),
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
                              segments: [
                                ButtonSegment(
                                  value: AsrMadhab.hanafi,
                                  label: Text(
                                    sNow.hanafi,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                ButtonSegment(
                                  value: AsrMadhab.shafi,
                                  label: Text(
                                    sNow.shafi,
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
                    const Divider(),
                    SwitchListTile(
                      secondary: Icon(Icons.event_note_outlined, color: primary),
                      title: Text(sNow.showBanglaDate),
                      value: state.showBanglaDate,
                      onChanged: state.setShowBanglaDate,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sNow.notifSettings,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        sNow.notifSound,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<NotificationSoundMode>(
                          segments: [
                            ButtonSegment(
                              value: NotificationSoundMode.system,
                              label: Text(
                                sNow.soundSystem,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            ButtonSegment(
                              value: NotificationSoundMode.azanChime,
                              label: Text(
                                sNow.soundAzanChime,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                          selected: {state.soundMode},
                          onSelectionChanged: (sel) =>
                              state.setSoundMode(sel.first),
                        ),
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
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sNow.language,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AppLanguage>(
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
                      const SizedBox(height: 16),
                      Text(
                        sNow.theme,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AppThemePreference>(
                          segments: [
                            ButtonSegment(
                              value: AppThemePreference.system,
                              label: Text(sNow.themeSystem),
                            ),
                            ButtonSegment(
                              value: AppThemePreference.light,
                              label: Text(sNow.themeLight),
                            ),
                            ButtonSegment(
                              value: AppThemePreference.amoled,
                              label: Text(sNow.themeAmoled),
                            ),
                          ],
                          selected: {state.themePreference},
                          onSelectionChanged: (sel) =>
                              state.setThemePreference(sel.first),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.battery_saver_rounded, color: gold),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              sNow.fixDelayedAzan,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sNow.fixDelayedAzanDesc,
                        style: TextStyle(fontSize: 12.5, color: muted),
                      ),
                      const SizedBox(height: 10),
                      Text(sNow.alarmTip1, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text(sNow.alarmTip2, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text(sNow.alarmTip3, style: const TextStyle(fontSize: 12.5)),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () async {
                            await state.requestNotificationPermissions();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(sNow.permissionRequested),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: Text(sNow.requestPermission),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Column(
                  children: [
                    Text(
                      '${sNow.appName} • ${sNow.aboutVersion}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sNow.privacyNote,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.5, color: muted),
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
