import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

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

  final state = AppState();
  await state.init();

  runApp(WaqtApp(state: state));
}

class WaqtApp extends StatelessWidget {
  final AppState state;

  const WaqtApp({super.key, required this.state});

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
      listenable: state,
      builder: (context, _) {
        return MaterialApp(
          title: state.s.appName,
          debugShowCheckedModeBanner: false,
          theme: WaqtTheme.light(),
          darkTheme: WaqtTheme.amoledDark(),
          themeMode: _resolveThemeMode(state.themePreference),
          home: HomeShell(state: state),
        );
      },
    );
  }
}
