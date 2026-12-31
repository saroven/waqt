import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/state/app_state.dart';
import 'screens/duas_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/today_screen.dart';
import 'screens/tools_screen.dart';
import 'widgets/glass.dart';

class HomeShell extends StatefulWidget {
  final AppState state;

  const HomeShell({super.key, required this.state});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.state.s;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return PopScope(
      // Back from any other tab returns to Today before leaving the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _index,
          children: [
            TodayScreen(state: widget.state),
            DuasScreen(state: widget.state),
            InsightsScreen(state: widget.state),
            ToolsScreen(state: widget.state),
          ],
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            bottomInset > 12 ? bottomInset : 12,
          ),
          child: GlassCard(
            blur: true,
            radius: 28,
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) {
                  HapticFeedback.selectionClick();
                  setState(() => _index = i);
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.schedule_outlined),
                    selectedIcon: const Icon(Icons.schedule_rounded),
                    label: s.tabToday,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.menu_book_outlined),
                    selectedIcon: const Icon(Icons.menu_book_rounded),
                    label: s.tabDuas,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.insights_outlined),
                    selectedIcon: const Icon(Icons.insights_rounded),
                    label: s.tabInsights,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.grid_view_outlined),
                    selectedIcon: const Icon(Icons.grid_view_rounded),
                    label: s.tabTools,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
