import 'package:material_ui/material_ui.dart';

import '../models/story_character.dart';

class CharacterCard extends StatelessWidget {
  const CharacterCard({super.key, required this.character, required this.onTap});

  final StoryCharacter character;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(child: ListTile(title: Text(character.name), onTap: onTap));
  }
}
