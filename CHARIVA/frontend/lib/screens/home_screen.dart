import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../app/responsive.dart';
import '../models/story_character.dart';
import '../screens/character_detail_screen.dart';
import '../screens/search_screen.dart';
import '../screens/tale_reader_screen.dart';
import '../state/app_state.dart';
import '../widgets/character_card.dart';
import '../widgets/heritage_widgets.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  void _openCharacter(BuildContext context, StoryCharacter character) {
    unawaited(AppState.of(context).recordView(character.id));
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CharacterDetailScreen(characterId: character.id)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final theme = Theme.of(context);
    final featured = state.featuredCharacters;
    final recentStories = state.recentlyViewed.map((id) => state.talesForCharacter(id)).expand((t) => t).toList();
    final displayedStories = (recentStories.isEmpty ? state.tales : recentStories).take(4).toList();
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        title: Row(children: [
          Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFF7A1F2B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.temple_hindu, color: Color(0xFF7A1F2B), size: 20)),
          const SizedBox(width: 10),
          const Text('CHARIVA'),
        ]),
        actions: [
          IconButton(icon: Icon(state.online ? Icons.cloud_done_outlined : Icons.offline_bolt_outlined, color: const Color(0xFFB45309)), tooltip: state.online ? 'Connected to API' : 'Offline mode', onPressed: () => widget.onNavigate(5)),
        ],
      ),
      body: HeritageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                children: [
                  TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 500), builder: (context, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child)), child: HeroBanner(characterCount: state.characters.length, cultureCount: state.cultures.length - 1)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _search,
                    onSubmitted: (value) {
                      if (value.trim().isEmpty) return;
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => SearchScreen(initialQuery: value.trim())));
                    },
                    decoration: InputDecoration(
                      hintText: 'Search characters, origins or stories...',
                      prefixIcon: const Icon(Icons.search, color: Color(0xFFB45309)),
                      filled: true, fillColor: Colors.white.withValues(alpha: 0.9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFFD4A017).withValues(alpha: 0.3))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: const Color(0xFFD4A017).withValues(alpha: 0.3))),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Explore', subtitle: 'Journey through timeless heritage'),
                  const SizedBox(height: 10),
                  GridView.count(
                    shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: context.characterGridColumns, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.45,
                    children: [
                      _NavCard(icon: Icons.person_outline, title: 'Characters', subtitle: '${state.characters.length} legends', colors: const [Color(0xFF7A1F2B), Color(0xFFB45309)], onTap: () => widget.onNavigate(1)),
                      _NavCard(icon: Icons.menu_book_outlined, title: 'Stories', subtitle: '${state.tales.length} folk tales', colors: const [Color(0xFFB45309), Color(0xFFD4A017)], onTap: () => widget.onNavigate(2)),
                      _NavCard(icon: Icons.quiz_outlined, title: 'Quiz', subtitle: '${state.quizQuestions.length} questions', colors: const [Color(0xFF0F766E), Color(0xFF2D9C8A)], onTap: () => widget.onNavigate(3)),
                      _NavCard(icon: Icons.bookmark_outline, title: 'Saved', subtitle: '${state.favorites.length + state.bookmarks.length} items', colors: const [Color(0xFF8B5E1A), Color(0xFFD4A017)], onTap: () => widget.onNavigate(4)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(title: 'Featured Characters', subtitle: 'Icons of mythology, epics and folklore', trailing: TextButton(onPressed: () => widget.onNavigate(1), child: const Text('See all'))),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 240,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal, itemCount: featured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final character = featured[index];
                        final tale = state.talesForCharacter(character.id).isNotEmpty ? state.talesForCharacter(character.id).first.title : character.culture;
                        return SizedBox(width: 170, child: CharacterCard(character: character, storyTitle: tale, isFavorite: state.isFavorite(character.id), onFavoriteToggle: () => state.toggleFavorite(character.id), onTap: () => _openCharacter(context, character)));
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Categories', subtitle: 'Browse by tradition and culture'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10, runSpacing: 10,
                    children: state.cultures.skip(1).map((culture) {
                      final color = _cultureColor(culture);
                      return InkWell(
                        onTap: () => widget.onNavigate(1),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: 150, padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [color.withValues(alpha: 0.18), Colors.white.withValues(alpha: 0.9)]),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: color.withValues(alpha: 0.25)),
                            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3))],
                          ),
                          child: Row(children: [
                            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)), child: Icon(_cultureIcon(culture), color: color, size: 20)),
                            const SizedBox(width: 10),
                            Expanded(child: Text(culture, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF4A2A1A)))),
                          ]),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(title: 'Epic Stories', subtitle: 'Ramayana, Mahabharata & timeless tales', trailing: TextButton(onPressed: () => widget.onNavigate(2), child: const Text('All stories'))),
                  const SizedBox(height: 10),
                  ...displayedStories.map((tale) {
                    final character = state.characterById(tale.characterId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TaleReaderScreen(taleId: tale.id))),
                          child: SizedBox(
                            height: 110,
                            child: Row(
                              children: [
                                SizedBox(width: 120, child: StoryArt(culture: tale.culture, characterImage: character?.image ?? '', height: 110)),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                                      Text(tale.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                                      const SizedBox(height: 4),
                                      Text('${character?.name ?? ''} · ${tale.readingMinutes} min', maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                                      const SizedBox(height: 6),
                                      Row(children: [Icon(Icons.auto_stories, size: 13, color: _cultureColor(tale.culture)), const SizedBox(width: 4), Text(tale.culture, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _cultureColor(tale.culture)))]),
                                    ]),
                                  ),
                                ),
                                const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.chevron_right, color: Color(0xFFB45309))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Color _cultureColor(String culture) {
    switch (culture) {
      case 'Ramayana': return const Color(0xFFB45309);
      case 'Mahabharata': return const Color(0xFF7A1F2B);
      case 'Greek Mythology': return const Color(0xFF355C7D);
      case 'Japanese Mythology': return const Color(0xFFB23A48);
      case 'West African Folklore': return const Color(0xFF1F6F5C);
      case 'Malay Folklore': return const Color(0xFF0F766E);
      case 'Indonesian Folklore': return const Color(0xFF8B5E1A);
      default: return const Color(0xFF7A1F2B);
    }
  }

  static IconData _cultureIcon(String culture) {
    switch (culture) {
      case 'Ramayana':
      case 'Mahabharata': return Icons.temple_hindu_outlined;
      case 'Greek Mythology': return Icons.account_balance_outlined;
      case 'Japanese Mythology': return Icons.wb_sunny_outlined;
      case 'West African Folklore': return Icons.public;
      case 'Malay Folklore': return Icons.sailing_outlined;
      case 'Indonesian Folklore': return Icons.volcano_outlined;
      default: return Icons.auto_awesome_outlined;
    }
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({required this.icon, required this.title, required this.subtitle, required this.colors, required this.onTap});
  final IconData icon; final String title; final String subtitle; final List<Color> colors; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(gradient: LinearGradient(colors: [colors[0].withValues(alpha: 0.12), Colors.white.withValues(alpha: 0.7)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(gradient: LinearGradient(colors: colors), borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: colors[0].withValues(alpha: 0.3), blurRadius: 6, offset: const Offset(0, 2))]), child: Icon(icon, color: Colors.white, size: 20)),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF3D1A14))),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ]),
          ]),
        ),
      ),
    );
  }
}
