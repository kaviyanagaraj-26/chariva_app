import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import 'tale_reader_screen.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  final TextEditingController _search = TextEditingController();
  String _culture = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final theme = Theme.of(context);
    var stories = state.searchTales(_search.text);
    if (_culture != 'All') {
      stories = stories.where((tale) => tale.culture == _culture).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Folk Tales')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search stories...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final culture in ['All', ...state.cultures.skip(1)])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(culture),
                        selected: culture == _culture,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _culture = culture),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SectionHeader(title: 'Traditional Stories', subtitle: '${stories.length} tales available offline'),
            const SizedBox(height: 8),
            if (stories.isEmpty)
              const EmptyState(icon: Icons.menu_book_outlined, title: 'No stories found')
            else
              ...stories.map(
                (tale) => Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(state.isBookmarked(tale.id) ? Icons.bookmark : Icons.bookmark_border),
                    ),
                    title: Text(tale.title),
                    subtitle: Text(
                      '${state.characterById(tale.characterId)?.name ?? ''} · ${tale.culture} · ${tale.readingMinutes} min',
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        state.isBookmarked(tale.id) ? Icons.bookmark : Icons.bookmark_border,
                        color: state.isBookmarked(tale.id) ? theme.colorScheme.primary : null,
                      ),
                      tooltip: state.isBookmarked(tale.id) ? 'Remove bookmark' : 'Bookmark story',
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
