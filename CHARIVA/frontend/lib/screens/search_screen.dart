import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/folk_tale.dart';
import '../models/story_character.dart';
import '../screens/character_detail_screen.dart';
import '../screens/tale_reader_screen.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final characters = state.filterCharacters(_query, 'All');
    final stories = state.searchTales(_query);
    final theme = Theme.of(context);

    void openCharacter(StoryCharacter character) {
      unawaited(state.recordView(character.id));
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => CharacterDetailScreen(characterId: character.id)),
      );
    }

    void openTale(FolkTale tale) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => TaleReaderScreen(taleId: tale.id)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Search CHARIVA')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Name, origin, story or keyword...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Characters',
              subtitle: '${characters.length} matched by name, origin, traits or story text',
            ),
            const SizedBox(height: 8),
            if (characters.isEmpty)
              const EmptyState(icon: Icons.person_search_outlined, title: 'No characters matched')
            else
              ...characters.map(
                (character) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(character.accent).withValues(alpha: 0.2),
                      child: Text(character.name.substring(0, 1)),
                    ),
                    title: Text(character.name),
                    subtitle: Text('${character.epithet} · ${character.region} · ${character.culture}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openCharacter(character),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            SectionHeader(title: 'Stories', subtitle: '${stories.length} matched in tale text'),
            const SizedBox(height: 8),
            if (stories.isEmpty)
              const EmptyState(icon: Icons.menu_book_outlined, title: 'No stories matched')
            else
              ...stories.map(
                (tale) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(tale.title),
                    subtitle: Text('${tale.culture} · ${tale.readingMinutes} min read'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openTale(tale),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
