import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/responsive.dart';
import '../models/story_character.dart';
import '../screens/character_detail_screen.dart';
import '../screens/search_screen.dart';
import '../state/app_state.dart';
import '../widgets/character_card.dart';
import '../widgets/culture_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';

class CharactersScreen extends StatefulWidget {
  const CharactersScreen({super.key});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  final TextEditingController _search = TextEditingController();
  String _culture = 'All';
  String _category = 'All';
  String _group = 'All';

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
    final results = state.filterCharacters(_search.text, _culture, _category, _group);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Traditional Characters'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Full search',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text('${results.length}', style: theme.textTheme.labelLarge),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search name, origin, story or keyword...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _search.clear();
                                  setState(() {});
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
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 0, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Category Group', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 46,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: AppState.traditionGroups.length,
                            itemBuilder: (context, index) {
                              final group = AppState.traditionGroups[index];
                              return CultureChip(
                                label: group,
                                selected: group == _group,
                                onSelected: (_) => setState(() => _group = group),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Tradition', style: theme.textTheme.labelLarge),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 46,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.cultures.length,
                            itemBuilder: (context, index) {
                              final culture = state.cultures[index];
                              return CultureChip(
                                label: culture,
                                selected: culture == _culture,
                                onSelected: (_) => setState(() => _culture = culture),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Text('Classification', style: theme.textTheme.labelLarge),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 46,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.categories.length,
                            itemBuilder: (context, index) {
                              final category = state.categories[index];
                              return CultureChip(
                                label: category,
                                selected: category == _category,
                                onSelected: (_) => setState(() => _category = category),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: SectionHeader(
                      title: 'Collection',
                      subtitle: 'Indian epics, mythology, folklore and regional traditions',
                    ),
                  ),
                ),
                if (results.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.search_off_outlined,
                      title: 'No matching characters',
                      message: 'Clear the filters or try another keyword.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: context.characterGridColumns,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final character = results[index];
                        return CharacterCard(
                          character: character,
                          isFavorite: state.isFavorite(character.id),
                          onFavoriteToggle: () => state.toggleFavorite(character.id),
                          onTap: () => _openCharacter(context, character),
                        );
                      },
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
