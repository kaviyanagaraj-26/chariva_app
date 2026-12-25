import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../screens/about_screen.dart';
import '../screens/character_detail_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/stories_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialCharacterId});

  final String? initialCharacterId;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final characterId = widget.initialCharacterId;
    if (characterId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CharacterDetailScreen(characterId: characterId),
          ),
        );
      });
    }
  }

  static const _destinations = [
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Characters'),
    NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Stories'),
    NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: 'Quiz'),
    NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'Favorites'),
    NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info), label: 'About'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final screens = [
      const HomeScreen(),
      const StoriesScreen(),
      const QuizScreen(),
      const FavoritesScreen(),
      const AboutScreen(),
    ];
    return Scaffold(
      body: state.ready
          ? IndexedStack(index: _index, children: screens)
          : const Center(child: CircularProgressIndicator()),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: _destinations,
      ),
    );
  }
}
