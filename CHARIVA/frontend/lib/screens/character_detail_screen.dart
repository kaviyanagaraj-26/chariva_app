import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/tale_reader_screen.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';

class CharacterDetailScreen extends StatelessWidget {
  const CharacterDetailScreen({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final character = state.characterById(characterId);
    if (character == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Character')),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Character not found',
          message: 'Return to the catalog and choose another character.',
        ),
      );
    }
    unawaited(state.recordView(character.id));
    final tales = state.talesForCharacter(character.id);
    final isFavorite = state.isFavorite(character.id);
    final theme = Theme.of(context);
    final accent = Color(character.accent);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: accent,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            actions: [
              IconButton(
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                color: Colors.white,
                tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                onPressed: () => state.toggleFavorite(character.id),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, accent.withValues(alpha: 0.65)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 82,
                          height: 82,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: character.image.isNotEmpty
                              ? SvgPicture.asset('assets/images/${character.image.split('/').last}')
                              : Icon(Icons.auto_stories, size: 38, color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          character.name,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          character.epithet,
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetaChip(icon: Icons.public_outlined, label: character.culture),
                      _MetaChip(icon: Icons.place_outlined, label: character.region),
                      _MetaChip(icon: Icons.history_edu_outlined, label: character.era),
                      _MetaChip(icon: Icons.category_outlined, label: character.category),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Origin & Description'),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            character.summary,
                            style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                          ),
                          if (character.background.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              character.background,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Traits'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: character.traits
                        .map((trait) => Chip(
                              label: Text(trait),
                              backgroundColor: accent.withValues(alpha: 0.12),
                              labelStyle: TextStyle(color: accent, fontWeight: FontWeight.w600),
                            ))
                        .toList(),
                  ),
                  if (character.culturalSignificance.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Cultural Significance'),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          character.culturalSignificance,
                          style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                        ),
                      ),
                    ),
                  ],
                  if (character.interestingFacts.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const SectionHeader(title: 'Interesting Facts'),
                    const SizedBox(height: 8),
                    ...character.interestingFacts.map(
                      (fact) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.stars_outlined, size: 18, color: accent),
                            const SizedBox(width: 8),
                            Expanded(child: Text(fact, style: theme.textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  const SectionHeader(title: 'Moral of the story'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.format_quote, color: accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            character.moral,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: theme.colorScheme.onSurface,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SectionHeader(title: 'Traditional Stories', subtitle: '${tales.length} story linked'),
                  const SizedBox(height: 10),
                  if (tales.isEmpty)
                    const EmptyState(icon: Icons.menu_book_outlined, title: 'No tales yet')
                  else
                    ...tales.map(
                      (tale) => Card(
                        child: ListTile(
                          leading: Icon(Icons.menu_book_outlined, color: accent),
                          title: Text(tale.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${tale.readingMinutes} min read · ${tale.culture}'
                            '${tale.paragraphs.isNotEmpty ? '\nExample: ${tale.paragraphs.first}' : ''}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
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
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.primary),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
