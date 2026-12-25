import 'package:material_ui/material_ui.dart';

import '../models/story_character.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    required this.character,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  final StoryCharacter character;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Color(character.accent);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(_iconFor(character.emblem), color: accent, size: 26),
                  ),
                  const Spacer(),
                  if (onFavoriteToggle != null)
                    IconButton(
                      onPressed: onFavoriteToggle,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                character.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                character.epithet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: accent),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  character.culture,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                character.summary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

IconData _iconFor(String emblem) {
  switch (emblem) {
    case 'bolt':
      return Icons.flash_on_outlined;
    case 'lotus':
      return Icons.spa_outlined;
    case 'bow':
      return Icons.architecture_outlined;
    case 'target':
      return Icons.my_location_outlined;
    case 'flute':
      return Icons.music_note_outlined;
    case 'crown':
      return Icons.workspace_premium_outlined;
    case 'compass':
      return Icons.explore_outlined;
    case 'wave':
      return Icons.water_outlined;
    case 'leaf':
      return Icons.eco_outlined;
    case 'owl':
      return Icons.visibility_outlined;
    case 'web':
      return Icons.hub_outlined;
    case 'sun':
      return Icons.wb_sunny_outlined;
    default:
      return Icons.auto_stories_outlined;
  }
}
