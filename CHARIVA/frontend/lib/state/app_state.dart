import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static const _favoritesKey = 'chariva_favorites';
  static const _bestScoreKey = 'chariva_best_score';

  final CharivaBackend _backend;

  CharivaBackend get backend => _backend;
  bool ready = false;
  List<StoryCharacter> characters = const [];
  List<FolkTale> tales = const [];
  List<QuizQuestion> quizQuestions = const [];
  Set<String> favorites = const {};
  int bestScore = 0;

  Future<void> load() async {
    final results = await Future.wait([
      BundledCatalog.loadCharacters(),
      BundledCatalog.loadTales(),
      BundledCatalog.loadQuiz(),
      SharedPreferences.getInstance(),
    ]);
    characters = results[0] as List<StoryCharacter>;
    tales = results[1] as List<FolkTale>;
    quizQuestions = results[2] as List<QuizQuestion>;
    final prefs = results[3] as SharedPreferences;
    try {
      final saved = prefs.getString(_favoritesKey);
      if (saved != null && saved.isNotEmpty) {
        favorites = _backend.deserializeFavorites(saved);
      }
      bestScore = prefs.getInt(_bestScoreKey) ?? 0;
    } catch (_) {
      favorites = const {};
      bestScore = 0;
    }
    ready = true;
    notifyListeners();
  }

  List<String> get cultures => _backend.cultures(characters);

  List<StoryCharacter> filterCharacters(String query, String culture) =>
      _backend.searchCharacters(characters, query, culture);

  List<FolkTale> talesForCharacter(String characterId) =>
      _backend.talesForCharacter(tales, characterId);

  StoryCharacter? characterById(String id) {
    for (final character in characters) {
      if (character.id == id) return character;
    }
    return null;
  }

  FolkTale? taleById(String id) {
    for (final tale in tales) {
      if (tale.id == id) return tale;
    }
    return null;
  }

  bool isFavorite(String id) => favorites.contains(id);

  Future<void> toggleFavorite(String id) async {
    final next = Set<String>.from(favorites);
    if (!next.add(id)) {
      next.remove(id);
    }
    favorites = next;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_favoritesKey, _backend.serializeFavorites(next));
    } catch (_) {}
  }

  Future<void> recordScore(int score) async {
    if (score <= bestScore) return;
    bestScore = score;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_bestScoreKey, score);
    } catch (_) {}
  }

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found above this widget');
    return scope!.notifier!;
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState state, required super.child})
      : super(notifier: state);
}
