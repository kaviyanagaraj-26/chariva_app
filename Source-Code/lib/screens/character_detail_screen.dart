import 'package:material_ui/material_ui.dart';

class CharacterDetailScreen extends StatelessWidget {
  const CharacterDetailScreen({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Character: $characterId')));
  }
}
