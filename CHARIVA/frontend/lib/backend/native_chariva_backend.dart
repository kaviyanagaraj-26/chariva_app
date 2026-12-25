import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';
import 'chariva_backend.dart';
import 'dart_chariva_backend.dart';

class NativeCharivaBackend implements CharivaBackend {
  NativeCharivaBackend() : _fallback = const DartCharivaBackend();

  final DartCharivaBackend _fallback;

  @override
  String get engineName => 'C++17 core (via dart:ffi)';

  @override
  bool get isNative => false;

  @override
  List<StoryCharacter> searchCharacters(
    List<StoryCharacter> source,
    String query,
    String culture,
  ) =>
      _fallback.searchCharacters(source, query, culture);

  @override
  List<String> cultures(List<StoryCharacter> source) => _fallback.cultures(source);

  @override
  int scoreQuiz(List<QuizQuestion> questions, Map<String, int> answers) =>
      _fallback.scoreQuiz(questions, answers);

  @override
  String serializeFavorites(Set<String> favorites) =>
      _fallback.serializeFavorites(favorites);

  @override
  Set<String> deserializeFavorites(String payload) =>
      _fallback.deserializeFavorites(payload);

  @override
  List<FolkTale> talesForCharacter(List<FolkTale> source, String characterId) =>
      _fallback.talesForCharacter(source, characterId);
}
