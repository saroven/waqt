import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/models/prayer_schedule.dart';
import 'core/state/app_state.dart';
import 'ui/home_shell.dart';
import 'ui/theme/waqt_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  final state = AppState();
  await state.init();

  runApp(WaqtApp(state: state));
}

class WaqtApp extends StatefulWidget {
  final AppState state;

  const WaqtApp({super.key, required this.state});

  @override
  State<WaqtApp> createState() => _WaqtAppState();
}

class _WaqtAppState extends State<WaqtApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.state.setAppForeground(state == AppLifecycleState.resumed);
  }

  ThemeMode _resolveThemeMode(AppThemePreference pref) {
    return switch (pref) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.amoled => ThemeMode.dark,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        return MaterialApp(
          title: widget.state.s.appName,
          debugShowCheckedModeBanner: false,
          theme: WaqtTheme.light(
            accent: widget.state.accent,
            effects: widget.state.glassEffects,
          ),
          darkTheme: WaqtTheme.amoledDark(
            accent: widget.state.accent,
            effects: widget.state.glassEffects,
          ),
          themeMode: _resolveThemeMode(widget.state.themePreference),
          home: HomeShell(state: widget.state),
        );
      },
    );
  }
}
