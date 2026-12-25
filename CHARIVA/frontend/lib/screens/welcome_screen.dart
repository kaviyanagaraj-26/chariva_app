import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onEnter});

  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 800;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: wide
                      ? Row(
                          children: [
                            Expanded(child: _Illustration()),
                            const SizedBox(width: 32),
                            Expanded(child: _Intro(theme: theme, onEnter: onEnter)),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Illustration(),
                            const SizedBox(height: 24),
                            _Intro(theme: theme, onEnter: onEnter),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SvgPicture.asset(
        'assets/images/welcome.svg',
        fit: BoxFit.cover,
        height: 260,
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.theme, required this.onEnter});

  final ThemeData theme;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'CULTURE & HERITAGE',
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.8,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'CHARIVA',
          style: theme.textTheme.displayMedium?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Stories of the traditions that shaped us',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 14),
        Text(
          'Meet the heroes, guardians, queens, sages and tricksters of Indian epics, folklore and regional storytelling — with tales, morals, quizzes and a saved collection that works even offline.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onEnter,
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Enter as Guest'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'No registration required · Works offline',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
