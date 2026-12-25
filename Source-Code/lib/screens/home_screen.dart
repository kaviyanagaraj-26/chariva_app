import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../widgets/hero_banner.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            HeroBanner(
              characterCount: state.characters.length,
              cultureCount: state.cultures.length - 1,
            ),
            const SizedBox(height: 24),
            const SectionHeader(
              title: 'Traditional Story Characters',
              subtitle: 'Heroes, guardians and tricksters from living traditions',
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  '${state.characters.length} characters loaded from the offline catalog.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
