import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/welcome_screen.dart';
import '../state/app_state.dart';
import '../widgets/app_shell.dart';
import 'theme.dart';

class CharivaApp extends StatefulWidget {
  const CharivaApp({super.key, this.state, this.showWelcome = true});

  final AppState? state;
  final bool showWelcome;

  @override
  State<CharivaApp> createState() => _CharivaAppState();
}

class _CharivaAppState extends State<CharivaApp> {
  late final AppState _state;
  bool _showWelcome = false;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? AppState();
    _state.load();
    if (widget.showWelcome) {
      SharedPreferences.getInstance().then((prefs) {
        if (!mounted) return;
        if (prefs.getBool('chariva_welcome_seen') != true) {
          setState(() => _showWelcome = true);
        }
      }).catchError((_) {});
    }
  }

  Future<void> _enterAsGuest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('chariva_welcome_seen', true);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _showWelcome = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: MaterialApp(
        title: 'CHARIVA',
        debugShowCheckedModeBanner: false,
        theme: CharivaTheme.light,
        darkTheme: CharivaTheme.dark,
        themeMode: ThemeMode.system,
        home: _showWelcome
            ? WelcomeScreen(onEnter: _enterAsGuest)
            : AppShell(
                initialCharacterId: kIsWeb ? Uri.base.queryParameters['character'] : null,
              ),
      ),
    );
  }
}
