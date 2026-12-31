import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../tool_registry.dart';
import '../widgets/glass.dart';
import 'search_screen.dart';

class ToolsScreen extends StatelessWidget {
  final AppState state;

  const ToolsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final s = state.s;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final tools = buildTools(s);
    List<ToolEntry> inGroup(ToolGroup g) =>
        tools.where((t) => t.group == g).toList(growable: false);
    Color accentOf(ToolEntry t) => t.gold ? scheme.secondary : scheme.primary;

    final quick = inGroup(ToolGroup.quick);
    final quickValues = [
      '${s.formatDigits(state.schedule.qiblaBearing.toStringAsFixed(1))}°',
      s.formatDigits('${state.tasbihCount}'),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          MediaQuery.paddingOf(context).bottom + 20,
        ),
        children: [
          Row(
            children: [
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  s.tabTools,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: s.search,
                onPressed: () => openSearch(context, state),
                icon: const Icon(Icons.search_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < quick.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: _QuickToolCard(
                    tool: quick[i],
                    accent: accentOf(quick[i]),
                    value: quickValues[i],
                    onTap: () => quick[i].open(context, state),
                  ),
                ),
              ],
            ],
          ),
          for (final (group, label) in [
            (ToolGroup.read, s.groupReadLearn),
            (ToolGroup.worship, s.groupWorship),
            (ToolGroup.plan, s.groupPlan),
            (ToolGroup.app, s.groupApp),
          ]) ...[
            SectionLabel(label),
            GlassCard(
              child: Column(
                children: [
                  for (final (i, tool) in inGroup(group).indexed) ...[
                    if (i > 0) const Divider(indent: 68),
                    ListTile(
                      leading: IconBadge(icon: tool.icon, color: accentOf(tool)),
                      title: Text(
                        tool.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        tool.subtitle,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      trailing: Icon(Icons.chevron_right_rounded, color: muted),
                      onTap: () => tool.open(context, state),
                    ),
                  ],
                  if (group == ToolGroup.app) ...[
                    const Divider(indent: 68),
                    ListTile(
                      leading: IconBadge(
                        icon: state.hasNotificationPermission
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_off_outlined,
                        color: state.hasNotificationPermission
                            ? scheme.primary
                            : scheme.secondary,
                      ),
                      title: Text(
                        s.scheduledAlertsCount(state.scheduledNotificationsCount),
                        style: const TextStyle(fontSize: 13.5),
                      ),
                      subtitle: Text(
                        state.canScheduleExactAlarms
                            ? s.exactAlarmsActive
                            : s.exactAlarmsInexact,
                        style: TextStyle(fontSize: 11.5, color: muted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickToolCard extends StatelessWidget {
  final ToolEntry tool;
  final Color accent;
  final String value;
  final VoidCallback onTap;

  const _QuickToolCard({
    required this.tool,
    required this.accent,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconBadge(icon: tool.icon, color: accent),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                tool.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
