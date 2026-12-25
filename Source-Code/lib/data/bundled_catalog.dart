import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';
import 'catalog_json.dart';

class BundledCatalog {
  static Future<List<StoryCharacter>> loadCharacters() async =>
      CatalogJson.characters(await CatalogJson.load('assets/data/characters.json'));

  static Future<List<FolkTale>> loadTales() async =>
      CatalogJson.tales(await CatalogJson.load('assets/data/tales.json'));

  static Future<List<QuizQuestion>> loadQuiz() async =>
      CatalogJson.quiz(await CatalogJson.load('assets/data/quiz.json'));
}
