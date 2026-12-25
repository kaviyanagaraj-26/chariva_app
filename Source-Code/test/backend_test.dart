import 'package:flutter_test/flutter_test.dart';

import 'package:chariva/backend/dart_chariva_backend.dart';
import 'package:chariva/data/catalog_json.dart';
import 'package:chariva/models/quiz_question.dart';
import 'package:chariva/models/story_character.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const backend = DartCharivaBackend();

  group('DartCharivaBackend', () {
    late List<StoryCharacter> characters;
    late List<QuizQuestion> questions;

    setUpAll(() async {
      characters = CatalogJson.characters(await CatalogJson.load('assets/data/characters.json'));
      questions = CatalogJson.quiz(await CatalogJson.load('assets/data/quiz.json'));
    });

    test('bundled catalog has 12 characters and 12 quiz questions', () {
      expect(characters, hasLength(12));
      expect(questions, hasLength(12));
    });

    test('cultures include All plus sorted unique traditions', () {
      final cultures = backend.cultures(characters);
      expect(cultures.first, 'All');
      expect(cultures.length, greaterThan(2));
      expect(
        cultures.skip(1).toList(),
        ['Greek Mythology', 'Japanese Mythology', 'Mahabharata', 'Nusantara', 'Ramayana', 'West African Folklore'],
      );
    });

    test('filters by culture and query', () {
      final ramayana = backend.searchCharacters(characters, '', 'Ramayana');
      expect(ramayana, hasLength(3));
      expect(backend.searchCharacters(characters, 'hanuman', 'All').single.name, 'Hanuman');
      expect(backend.searchCharacters(characters, 'nonexistent', 'All'), isEmpty);
    });

    test('scores quiz against answer key', () {
      final answers = {
        for (final question in questions) question.id: question.answerIndex,
      };
      expect(backend.scoreQuiz(questions, answers), 12);
      expect(backend.scoreQuiz(questions, const {}), 0);
    });

    test('serializes favorites round trip', () {
      final result = backend.deserializeFavorites(
        backend.serializeFavorites({'sita', 'hanuman'}),
      );
      expect(result, {'sita', 'hanuman'});
    });
  });
}
