import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';

abstract interface class CharivaBackend {
  String get engineName;
  bool get isNative;
  List<StoryCharacter> searchCharacters(List<StoryCharacter> source, String query, String culture);
  List<String> cultures(List<StoryCharacter> source);
  int scoreQuiz(List<QuizQuestion> questions, Map<String, int> answers);
  String serializeFavorites(Set<String> favorites);
  Set<String> deserializeFavorites(String payload);
  List<FolkTale> talesForCharacter(List<FolkTale> source, String characterId);
}
