import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/app_shell.dart';
import 'theme.dart';

class CharivaApp extends StatefulWidget {
  const CharivaApp({super.key, this.state});

  final AppState? state;

  @override
  State<CharivaApp> createState() => _CharivaAppState();
}

class _CharivaAppState extends State<CharivaApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? AppState();
    _state.load();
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
        home: AppShell(
          initialCharacterId: kIsWeb ? Uri.base.queryParameters['character'] : null,
        ),
      ),
    );
  }
}
