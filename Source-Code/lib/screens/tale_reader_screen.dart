import 'package:material_ui/material_ui.dart';

class TaleReaderScreen extends StatelessWidget {
  const TaleReaderScreen({super.key, required this.taleId});

  final String taleId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Tale: $taleId')));
  }
}
