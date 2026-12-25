import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';

class CatalogJson {
  static List<StoryCharacter> characters(List<dynamic> raw) =>
      raw.map((e) => StoryCharacter.fromJson(e as Map<String, dynamic>)).toList();

  static List<FolkTale> tales(List<dynamic> raw) =>
      raw.map((e) => FolkTale.fromJson(e as Map<String, dynamic>)).toList();

  static List<QuizQuestion> quiz(List<dynamic> raw) =>
      raw.map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>)).toList();

  static Future<List<dynamic>> load(String path) async {
    final text = await rootBundle.loadString(path);
    return json.decode(text) as List<dynamic>;
  }
}
