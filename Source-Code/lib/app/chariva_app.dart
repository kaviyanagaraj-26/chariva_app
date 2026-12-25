import 'package:material_ui/material_ui.dart';

import '../widgets/app_shell.dart';
import 'theme.dart';

class CharivaApp extends StatelessWidget {
  const CharivaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CHARIVA',
      debugShowCheckedModeBanner: false,
      theme: CharivaTheme.light,
      darkTheme: CharivaTheme.dark,
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
