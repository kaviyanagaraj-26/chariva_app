import 'package:material_ui/material_ui.dart';
import '../models/story_character.dart';
import 'heritage_widgets.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({
    super.key,
    required this.character,
    required this.onTap,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.storyTitle,
  });

  final StoryCharacter character;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final String? storyTitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = Color(character.accent);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent.withValues(alpha: 0.14), theme.cardColor, const Color(0xFFFFF3E0).withValues(alpha: 0.7)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [accent.withValues(alpha: 0.28), accent.withValues(alpha: 0.08)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        ),
                        child: Center(child: Padding(padding: const EdgeInsets.all(10), child: CharacterImage(image: character.image, size: 92))),
                      ),
                    ),
                    Positioned(top: 6, left: 6, child: _pill(context, character.culture, accent)),
                    if (onFavoriteToggle != null)
                      Positioned(
                        top: 2, right: 2,
                        child: IconButton(
                          onPressed: onFavoriteToggle,
                          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red.shade700 : Colors.white, size: 22),
                          style: IconButton.styleFrom(backgroundColor: Colors.black.withValues(alpha: 0.18)),
                          tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(character.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: const Color(0xFF5A1A1A))),
                      const SizedBox(height: 2),
                      Text(character.epithet, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall?.copyWith(color: accent, fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(Icons.menu_book_rounded, size: 13, color: theme.colorScheme.tertiary),
                          const SizedBox(width: 4),
                          Expanded(child: Text(storyTitle ?? character.culture, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, String text, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.18), blurRadius: 6)]),
      child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: accent)),
    );
  }
}
