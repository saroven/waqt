import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../theme/waqt_theme.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';
import 'tasbih_screen.dart';

class ToolsScreen extends StatelessWidget {
  final AppState state;

  const ToolsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? WaqtColors.darkPrimary : WaqtColors.lightPrimary;
    final gold = isDark ? WaqtColors.darkGold : WaqtColors.lightGold;
    final muted = isDark ? WaqtColors.darkTextMuted : WaqtColors.lightTextMuted;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
            child: Text(
              s.tabTools,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          _ToolTile(
            icon: Icons.explore_rounded,
            accent: primary,
            title: s.qiblaCompass,
            subtitle:
                '${s.qiblaSubtitle} • ${s.formatDigits(state.schedule.qiblaBearing.toStringAsFixed(1))}°',
            muted: muted,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => QiblaScreen(state: state),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ToolTile(
            icon: Icons.touch_app_rounded,
            accent: gold,
            title: s.tasbihCounter,
            subtitle:
                '${s.tasbihSubtitle} • ${s.formatDigits('${state.tasbihCount}')}',
            muted: muted,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ListenableBuilder(
                  listenable: state,
                  builder: (_, _) => TasbihScreen(state: state),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ToolTile(
            icon: Icons.tune_rounded,
            accent: primary,
            title: s.settings,
            subtitle: s.settingsSubtitle,
            muted: muted,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(state: state),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: primary, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      s.privacyNote,
                      style: TextStyle(fontSize: 12.5, color: muted, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final Color muted;
  final VoidCallback onTap;

  const _ToolTile({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: accent, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12.5, color: muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
