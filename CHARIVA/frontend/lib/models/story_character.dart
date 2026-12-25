class StoryCharacter {
  const StoryCharacter({
    required this.id,
    required this.name,
    required this.epithet,
    required this.culture,
    required this.region,
    required this.era,
    required this.category,
    required this.summary,
    required this.traits,
    required this.moral,
    required this.accent,
    required this.emblem,
    required this.taleIds,
    this.background = '',
    this.culturalSignificance = '',
    this.interestingFacts = const [],
    this.image = '',
  });

  final String id;
  final String name;
  final String epithet;
  final String culture;
  final String region;
  final String era;
  final String category;
  final String summary;
  final List<String> traits;
  final String moral;
  final int accent;
  final String emblem;
  final List<String> taleIds;
  final String background;
  final String culturalSignificance;
  final List<String> interestingFacts;
  final String image;

  factory StoryCharacter.fromJson(Map<String, dynamic> json) {
    return StoryCharacter(
      id: json['id'] as String,
      name: json['name'] as String,
      epithet: json['epithet'] as String,
      culture: json['culture'] as String,
      region: json['region'] as String,
      era: json['era'] as String,
      category: json['category'] as String,
      summary: json['summary'] as String,
      traits: List<String>.from(json['traits'] as List<dynamic>),
      moral: json['moral'] as String,
      accent: int.parse(json['accent'] as String, radix: 16),
      emblem: json['emblem'] as String,
      taleIds: List<String>.from(json['taleIds'] as List<dynamic>),
      background: (json['background'] as String?) ?? '',
      culturalSignificance: (json['culturalSignificance'] as String?) ?? '',
      interestingFacts: json['interestingFacts'] != null
          ? List<String>.from(json['interestingFacts'] as List<dynamic>)
          : const [],
      image: (json['image'] as String?) ?? '',
    );
  }
}
