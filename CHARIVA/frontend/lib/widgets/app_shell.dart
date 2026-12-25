import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../screens/characters_screen.dart';
import '../screens/character_detail_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/saved_screen.dart';
import '../screens/stories_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialCharacterId});

  final String? initialCharacterId;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _destinations = [
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Characters'),
    NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Stories'),
    NavigationDestination(icon: Icon(Icons.quiz_outlined), selectedIcon: Icon(Icons.quiz), label: 'Quiz'),
    NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Saved'),
    NavigationDestination(icon: Icon(Icons.account_circle_outlined), selectedIcon: Icon(Icons.account_circle), label: 'Profile'),
  ];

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

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final screens = [
      HomeScreen(onNavigate: (index) => setState(() => _index = index)),
      const CharactersScreen(),
      const StoriesScreen(),
      const QuizScreen(),
      const SavedScreen(),
      const ProfileScreen(),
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
