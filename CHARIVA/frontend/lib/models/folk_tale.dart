class FolkTale {
  const FolkTale({
    required this.id,
    required this.title,
    required this.characterId,
    required this.culture,
    required this.readingMinutes,
    required this.paragraphs,
    required this.moral,
    this.image = '',
  });

  final String id;
  final String title;
  final String characterId;
  final String culture;
  final int readingMinutes;
  final List<String> paragraphs;
  final String moral;
  final String image;

  factory FolkTale.fromJson(Map<String, dynamic> json) {
    return FolkTale(
      id: json['id'] as String,
      title: json['title'] as String,
      characterId: json['characterId'] as String,
      culture: json['culture'] as String,
      readingMinutes: json['readingMinutes'] as int,
      paragraphs: List<String>.from(json['paragraphs'] as List<dynamic>),
      moral: json['moral'] as String,
      image: (json['image'] as String?) ?? '',
    );
  }
}
