import 'package:material_ui/material_ui.dart';
import '../screens/character_detail_screen.dart';
import '../screens/tale_reader_screen.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/heritage_widgets.dart';
import '../widgets/section_header.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final favorites = state.favoriteCharacters;
    final bookmarks = state.bookmarkedTales;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Collection')),
      body: HeritageBackground(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 24), children: [
            _banner('Your Heritage Collection', 'Favourite characters and bookmarked stories', Icons.collections_bookmark_outlined),
            const SizedBox(height: 18),
            SectionHeader(title: 'Favourite Characters', subtitle: '${favorites.length} saved'),
            const SizedBox(height: 8),
            if (favorites.isEmpty)
              const EmptyState(icon: Icons.favorite_border, title: 'No favourite characters yet', message: 'Tap the heart on a character to save them here.')
            else
              ...favorites.map((character) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),
                      leading: Container(width: 56, height: 56, decoration: BoxDecoration(color: Color(character.accent).withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)), child: Padding(padding: const EdgeInsets.all(6), child: CharacterImage(image: character.image, size: 44))),
                      title: Text(character.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${character.culture} · ${character.epithet}'),
                      trailing: IconButton(icon: const Icon(Icons.favorite, color: Color(0xFFB23A48)), onPressed: () => state.toggleFavorite(character.id)),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CharacterDetailScreen(characterId: character.id))),
                    ),
                  )),
            const SizedBox(height: 20),
            SectionHeader(title: 'Bookmarked Stories', subtitle: '${bookmarks.length} saved'),
            const SizedBox(height: 8),
            if (bookmarks.isEmpty)
              const EmptyState(icon: Icons.bookmark_border, title: 'No bookmarked stories yet', message: 'Save a tale to read it again later.')
            else
              ...bookmarks.map((tale) {
                final character = state.characterById(tale.characterId);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 62, height: 62, child: StoryArt(culture: tale.culture, characterImage: character?.image ?? '', height: 62))),
                    title: Text(tale.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${tale.culture} · ${tale.readingMinutes} min'),
                    trailing: IconButton(icon: const Icon(Icons.bookmark, color: Color(0xFFB45309)), onPressed: () => state.toggleBookmark(tale.id)),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TaleReaderScreen(taleId: tale.id))),
                  ),
                );
              }),
          ]),
        ),
      ),
    );
  }

  Widget _banner(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF8B5E1A), Color(0xFFD4A017)]), borderRadius: BorderRadius.circular(20)),
      child: Row(children: [Icon(icon, color: Colors.white, size: 34), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)), Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 12))]))]),
    );
  }
}
