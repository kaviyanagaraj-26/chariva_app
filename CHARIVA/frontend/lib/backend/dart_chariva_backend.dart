import 'dart:convert';

import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';
import 'chariva_backend.dart';

class DartCharivaBackend implements CharivaBackend {
  const DartCharivaBackend();

  @override
  String get engineName => 'Dart portable core';

  @override
  bool get isNative => false;

  @override
  List<StoryCharacter> searchCharacters(
    List<StoryCharacter> source,
    String query,
    String culture,
  ) {
    final q = query.trim().toLowerCase();
    return source.where((c) {
      final matchesCulture = culture == 'All' || c.culture == culture;
      final matchesQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.epithet.toLowerCase().contains(q) ||
          c.culture.toLowerCase().contains(q) ||
          c.summary.toLowerCase().contains(q);
      return matchesCulture && matchesQuery;
    }).toList();
  }

  @override
  List<String> cultures(List<StoryCharacter> source) {
    final set = <String>{'All', ...source.map((c) => c.culture)};
    final list = set.toList()..sort();
    return [list.first, ...list.skip(1)];
  }

  @override
  int scoreQuiz(List<QuizQuestion> questions, Map<String, int> answers) {
    var score = 0;
    for (final question in questions) {
      if (answers[question.id] == question.answerIndex) {
        score++;
      }
    }
    return score;
  }

  @override
  String serializeFavorites(Set<String> favorites) => json.encode(favorites.toList()..sort());

  @override
  Set<String> deserializeFavorites(String payload) {
    final decoded = json.decode(payload) as List<dynamic>;
    return decoded.map((e) => e as String).toSet();
  }

  @override
  List<FolkTale> talesForCharacter(List<FolkTale> source, String characterId) =>
      source.where((t) => t.characterId == characterId).toList();
}
