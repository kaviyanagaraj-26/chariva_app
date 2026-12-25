import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../app/responsive.dart';
import '../models/story_character.dart';
import '../screens/character_detail_screen.dart';
import '../screens/search_screen.dart';
import '../screens/tale_reader_screen.dart';
import '../state/app_state.dart';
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
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openCharacter(BuildContext context, StoryCharacter character) {
    unawaited(AppState.of(context).recordView(character.id));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CharacterDetailScreen(characterId: character.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final theme = Theme.of(context);
    final featured = state.featuredCharacters;
    final recentStories = state.recentlyViewed
        .map((id) => state.talesForCharacter(id))
        .expand((t) => t)
        .toList();
    final displayedStories = recentStories.isEmpty
        ? state.tales.take(3).toList()
        : recentStories.take(4).toList();
    final maxWidth = context.contentMaxWidth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHARIVA'),
        actions: [
          IconButton(
            icon: Icon(state.online ? Icons.cloud_done_outlined : Icons.offline_bolt_outlined),
            tooltip: state.online ? 'Connected to API' : 'Offline mode',
            onPressed: () => widget.onNavigate(5),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                HeroBanner(
                  characterCount: state.characters.length,
                  cultureCount: state.cultures.length - 1,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onSubmitted: (value) {
                    if (value.trim().isEmpty) return;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SearchScreen(initialQuery: value.trim()),
                      ),
                    );
                  },
                  decoration: InputDecoration(
                    hintText: 'Search characters, origins or stories...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Explore'),
                const SizedBox(height: 10),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: context.characterGridColumns,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.45,
                  children: [
                    _NavCard(
                      icon: Icons.person_outline,
                      title: 'Characters',
                      subtitle: '${state.characters.length} legends',
                      color: theme.colorScheme.primary,
                      onTap: () => widget.onNavigate(1),
                    ),
                    _NavCard(
                      icon: Icons.menu_book_outlined,
                      title: 'Stories',
                      subtitle: '${state.tales.length} folk tales',
                      color: theme.colorScheme.tertiary,
                      onTap: () => widget.onNavigate(2),
                    ),
                    _NavCard(
                      icon: Icons.quiz_outlined,
                      title: 'Quiz',
                      subtitle: '${state.quizQuestions.length} questions',
                      color: const Color(0xFF0F766E),
                      onTap: () => widget.onNavigate(3),
                    ),
                    _NavCard(
                      icon: Icons.bookmark_outline,
                      title: 'Saved',
                      subtitle: '${state.favorites.length + state.bookmarks.length} items',
                      color: const Color(0xFF9D174D),
                      onTap: () => widget.onNavigate(4),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Featured Characters',
                  subtitle: 'Icons of mythology, epics and folklore',
                  trailing: TextButton(
                    onPressed: () => widget.onNavigate(1),
                    child: const Text('See all'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 186,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: featured.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final character = featured[index];
                      return SizedBox(
                        width: 150,
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => _openCharacter(context, character),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Container(
                                    width: double.infinity,
                                    color: Color(character.accent).withValues(alpha: 0.18),
                                    child: Center(
                                      child: character.image.isNotEmpty
                                          ? SvgPicture.asset(
                                              'assets/images/${character.image.split('/').last}',
                                              width: 64,
                                              height: 64,
                                            )
                                          : Icon(Icons.auto_stories, color: Color(character.accent)),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        character.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      Text(
                                        character.culture,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Categories', subtitle: 'Browse by tradition and classification'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: state.cultures.skip(1).map((culture) {
                    return ActionChip(
                      label: Text(culture),
                      onPressed: () => widget.onNavigate(1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Recently Viewed Stories',
                  subtitle: 'Continue where you left off',
                  trailing: TextButton(
                    onPressed: () => widget.onNavigate(2),
                    child: const Text('All stories'),
                  ),
                ),
                const SizedBox(height: 8),
                ...displayedStories.map(
                  (tale) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(tale.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${tale.culture} · ${tale.readingMinutes} min read'),
                      trailing: const Icon(Icons.chevron_right),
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
        ),
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
