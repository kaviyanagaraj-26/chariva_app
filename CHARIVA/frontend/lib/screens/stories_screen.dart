import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/heritage_widgets.dart';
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
  void dispose() { _search.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final theme = Theme.of(context);
    var stories = state.searchTales(_search.text);
    if (_culture != 'All') stories = stories.where((tale) => tale.culture == _culture).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Folk Tales & Epics')),
      body: HeritageBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF7A1F2B), Color(0xFFB45309)]),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: const Color(0xFF7A1F2B).withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 5))],
                ),
                child: Row(children: [
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Stories of Valor & Wisdom', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    SizedBox(height: 4),
                    Text('Ramayana, Mahabharata and world folklore', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ])),
                  Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle), child: const Icon(Icons.menu_book, color: Colors.white, size: 30)),
                ]),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(hintText: 'Search stories...', prefixIcon: const Icon(Icons.search, color: Color(0xFFB45309)), filled: true, fillColor: Colors.white.withValues(alpha: 0.92), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: ListView(scrollDirection: Axis.horizontal, children: [
                  for (final culture in ['All', ...state.cultures.skip(1)])
                    Padding(padding: const EdgeInsets.only(right: 8), child: FilterChip(label: Text(culture), selected: culture == _culture, showCheckmark: false, selectedColor: const Color(0xFFB45309).withValues(alpha: 0.2), onSelected: (_) => setState(() => _culture = culture))),
                ]),
              ),
              const SizedBox(height: 14),
              SectionHeader(title: 'Traditional Stories', subtitle: '${stories.length} tales available offline'),
              const SizedBox(height: 10),
              if (stories.isEmpty)
                const EmptyState(icon: Icons.menu_book_outlined, title: 'No stories found')
              else
                ...stories.map((tale) {
                  final character = state.characterById(tale.characterId);
                  final accent = Color(character?.accent ?? 0xFFB45309);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TaleReaderScreen(taleId: tale.id))),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Stack(children: [
                            StoryArt(culture: tale.culture, characterImage: character?.image ?? '', height: 150),
                            Positioned(top: 10, right: 10, child: Material(color: Colors.white.withValues(alpha: 0.9), shape: const CircleBorder(), child: IconButton(icon: Icon(state.isBookmarked(tale.id) ? Icons.bookmark : Icons.bookmark_border, color: state.isBookmarked(tale.id) ? accent : Colors.black54), tooltip: state.isBookmarked(tale.id) ? 'Remove bookmark' : 'Bookmark story', onPressed: () => state.toggleBookmark(tale.id)))),
                          ]),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(tale.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text('${character?.name ?? ''} · ${tale.culture} · ${tale.readingMinutes} min read', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                              const SizedBox(height: 8),
                              Text(tale.paragraphs.isNotEmpty ? tale.paragraphs.first : '', maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(height: 1.5)),
                              const SizedBox(height: 10),
                              Row(children: [
                                Icon(Icons.auto_awesome, size: 14, color: accent),
                                const SizedBox(width: 6),
                                Expanded(child: Text(tale.moral, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: accent))),
                                const Text('Read', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF7A1F2B))),
                                const Icon(Icons.chevron_right, size: 18, color: Color(0xFF7A1F2B)),
                              ]),
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
