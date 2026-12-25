import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(state.displayName.substring(0, 1))),
                title: Text(state.displayName),
                subtitle: Text(state.online ? 'Guest mode · Online sync ready' : 'Guest mode · Offline-first'),
                trailing: Text('Best ${state.bestScore}', style: theme.textTheme.titleMedium),
              ),
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'Activity'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StatChip(label: 'Favorites', value: '${state.favorites.length}'),
                _StatChip(label: 'Bookmarks', value: '${state.bookmarks.length}'),
                _StatChip(label: 'Viewed', value: '${state.recentlyViewed.length}'),
                _StatChip(label: 'Quizzes', value: '${state.quizHistory.length}'),
              ],
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'Preferences'),
            SwitchListTile(
              title: const Text('Offline-only mode'),
              subtitle: const Text('Use bundled data and skip API sync'),
              value: state.offlineOnly,
              onChanged: (v) => state.updatePreferences(offline: v),
            ),
            ListTile(
              title: const Text('Theme'),
              subtitle: Text(state.themeMode),
              trailing: DropdownButton<String>(
                value: state.themeMode,
                items: const [
                  DropdownMenuItem(value: 'system', child: Text('System')),
                  DropdownMenuItem(value: 'light', child: Text('Light')),
                  DropdownMenuItem(value: 'dark', child: Text('Dark')),
                ],
                onChanged: (v) {
                  if (v != null) state.updatePreferences(theme: v);
                },
              ),
            ),
            ListTile(
              title: const Text('API URL (optional)'),
              subtitle: Text(state.apiBaseUrl.isEmpty ? 'Not configured' : state.apiBaseUrl),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final controller = TextEditingController(text: state.apiBaseUrl);
                final value = await showDialog<String>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Set API URL'),
                    content: TextField(
                      controller: controller,
                      decoration: const InputDecoration(hintText: 'https://your-api.example.com'),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                      FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
                    ],
                  ),
                );
                if (value != null) await state.updatePreferences(apiUrl: value);
              },
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'Recent Quiz Scores'),
            const SizedBox(height: 8),
            if (state.quizHistory.isEmpty)
              const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No quiz attempts yet.')))
            else
              ...state.quizHistory.take(5).map((entry) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.quiz_outlined),
                      title: Text('Score ${entry['score']}/${entry['total']}'),
                      subtitle: Text('${entry['percentage'] ?? entry['percent'] ?? 0}%'),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}
