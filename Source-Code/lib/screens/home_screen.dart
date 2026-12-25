import 'package:material_ui/material_ui.dart';

import '../models/story_character.dart';
import '../screens/character_detail_screen.dart';
import '../state/app_state.dart';
import '../widgets/character_card.dart';
import '../widgets/culture_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();
  String _culture = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openCharacter(BuildContext context, StoryCharacter character) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CharacterDetailScreen(characterId: character.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final results = state.filterCharacters(_search.text, _culture);
    final cultures = state.cultures;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: HeroBanner(
                  characterCount: state.characters.length,
                  cultureCount: cultures.length - 1,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search characters, cultures or traits...',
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
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  itemCount: cultures.length,
                  itemBuilder: (context, index) {
                    final culture = cultures[index];
                    return CultureChip(
                      label: culture,
                      selected: culture == _culture,
                      onSelected: (_) => setState(() => _culture = culture),
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: SectionHeader(
                  title: 'Characters',
                  subtitle: '${results.length} of ${state.characters.length} shown',
                ),
              ),
            ),
            if (results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'No characters found',
                  message: 'Try a different name, culture or keyword.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.crossAxisExtent >= 900
                        ? 4
                        : constraints.crossAxisExtent >= 600
                            ? 3
                            : 2;
                    return SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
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
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
