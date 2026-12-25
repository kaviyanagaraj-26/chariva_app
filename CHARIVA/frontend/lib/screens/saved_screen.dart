import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import 'character_detail_screen.dart';
import 'tale_reader_screen.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final favorites = state.favoriteCharacters;
    final bookmarks = state.bookmarkedTales;

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Collection')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SectionHeader(title: 'Favourite Characters', subtitle: '${favorites.length} saved'),
            const SizedBox(height: 8),
            if (favorites.isEmpty)
              const EmptyState(icon: Icons.favorite_border, title: 'No favourite characters yet')
            else
              ...favorites.map(
                (character) => Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Text(character.name.substring(0, 1))),
                    title: Text(character.name),
                    subtitle: Text('${character.culture} · ${character.epithet}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite),
                      onPressed: () => state.toggleFavorite(character.id),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CharacterDetailScreen(characterId: character.id),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            SectionHeader(title: 'Bookmarked Stories', subtitle: '${bookmarks.length} saved'),
            const SizedBox(height: 8),
            if (bookmarks.isEmpty)
              const EmptyState(icon: Icons.bookmark_border, title: 'No bookmarked stories yet')
            else
              ...bookmarks.map(
                (tale) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(tale.title),
                    subtitle: Text('${tale.culture} · ${tale.readingMinutes} min'),
                    trailing: IconButton(
                      icon: const Icon(Icons.bookmark),
                      onPressed: () => state.toggleBookmark(tale.id),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TaleReaderScreen(taleId: tale.id),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
