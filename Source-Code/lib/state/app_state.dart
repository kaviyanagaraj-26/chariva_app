import 'package:flutter/foundation.dart';

import '../backend/chariva_backend.dart';
import '../backend/dart_chariva_backend.dart';
import '../backend/native_chariva_backend.dart';
import '../data/bundled_catalog.dart';
import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';

class AppState extends ChangeNotifier {
  AppState({CharivaBackend? backend}) : _backend = backend ?? _defaultBackend();

  static CharivaBackend _defaultBackend() =>
      kIsWeb ? const DartCharivaBackend() : NativeCharivaBackend();

  final CharivaBackend _backend;

  CharivaBackend get backend => _backend;
  bool ready = false;
  List<StoryCharacter> characters = const [];
  List<FolkTale> tales = const [];
  List<QuizQuestion> quizQuestions = const [];
  Set<String> favorites = const {};
  int bestScore = 0;

  Future<void> load() async {
    characters = await BundledCatalog.loadCharacters();
    tales = await BundledCatalog.loadTales();
    quizQuestions = await BundledCatalog.loadQuiz();
    ready = true;
    notifyListeners();
  }
}
