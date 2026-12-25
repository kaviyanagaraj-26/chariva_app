class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.characterId,
    required this.explanation,
  });

  final String id;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String characterId;
  final String explanation;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      prompt: json['prompt'] as String,
      options: List<String>.from(json['options'] as List<dynamic>),
      answerIndex: json['answerIndex'] as int,
      characterId: json['characterId'] as String,
      explanation: json['explanation'] as String,
    );
  }
}
