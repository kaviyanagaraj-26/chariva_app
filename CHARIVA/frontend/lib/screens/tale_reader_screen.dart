import 'package:material_ui/material_ui.dart';

import '../app/responsive.dart';
import '../state/app_state.dart';
import 'character_detail_screen.dart';

class TaleReaderScreen extends StatefulWidget {
  const TaleReaderScreen({super.key, required this.taleId});

  final String taleId;

  @override
  State<TaleReaderScreen> createState() => _TaleReaderScreenState();
}

class _TaleReaderScreenState extends State<TaleReaderScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppState.of(context).recordTaleRead(widget.taleId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final tale = state.taleById(widget.taleId);
    final theme = Theme.of(context);
    if (tale == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Story')),
        body: const Center(child: Text('Story unavailable offline.')),
      );
    }
    final character = state.characterById(tale.characterId);
    final bookmarked = state.isBookmarked(tale.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(tale.title),
        actions: [
          IconButton(
            icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
            tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark story',
            onPressed: () => state.toggleBookmark(tale.id),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(character?.accent ?? 0xFFB45309),
                        theme.colorScheme.primary.withValues(alpha: 0.75),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tale.culture, style: theme.textTheme.labelLarge?.copyWith(color: Colors.white)),
                      const SizedBox(height: 6),
                      Text(tale.title, style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('${tale.readingMinutes} min read', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...tale.paragraphs.map(
                  (paragraph) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(paragraph, style: theme.textTheme.bodyLarge?.copyWith(height: 1.75)),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Moral of the Story', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(tale.moral, style: theme.textTheme.bodyMedium?.copyWith(height: 1.6)),
                      ],
                    ),
                  ),
                ),
                if (character != null) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => CharacterDetailScreen(characterId: character.id),
                      ),
                    ),
                    icon: const Icon(Icons.person_outline),
                    label: Text('About ${character.name}'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
