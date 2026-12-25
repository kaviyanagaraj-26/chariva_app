import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../backend/api_client.dart';
import '../backend/chariva_backend.dart';
import '../backend/dart_chariva_backend.dart';
import '../backend/native_chariva_backend.dart';
import '../data/bundled_catalog.dart';
import '../models/folk_tale.dart';
import '../models/quiz_question.dart';
import '../models/story_character.dart';

class AppState extends ChangeNotifier {
  AppState({CharivaBackend? backend, String? apiBaseUrl})
      : _backend = backend ?? _defaultBackend(),
        apiBaseUrl = apiBaseUrl ?? const String.fromEnvironment('CHARIVA_API_URL');

  static CharivaBackend _defaultBackend() =>
      kIsWeb ? const DartCharivaBackend() : NativeCharivaBackend();

  static const _favoritesKey = 'chariva_favorites';
  static const _bookmarksKey = 'chariva_bookmarks';
  static const _recentKey = 'chariva_recent';
  static const _activitiesKey = 'chariva_activities';
  static const _scoresKey = 'chariva_scores';
  static const _prefsKey = 'chariva_preferences';
  static const _apiUrlKey = 'chariva_api_url';

  final CharivaBackend _backend;
  ApiClient? _api;

  CharivaBackend get backend => _backend;
  ApiClient? get api => _api;
  bool get online => _api != null && !offlineOnly;
  String apiBaseUrl;
  bool ready = false;
  String? syncError;

  List<StoryCharacter> characters = const [];
  List<FolkTale> tales = const [];
  List<QuizQuestion> quizQuestions = const [];
  Set<String> favorites = const {};
  Set<String> bookmarks = const {};
  List<String> recentlyViewed = const [];
  List<Map<String, dynamic>> activities = const [];
  List<Map<String, dynamic>> quizHistory = const [];
  int bestScore = 0;
  String displayName = 'Guest Explorer';
  String themeMode = 'system';
  bool offlineOnly = true;
  String language = 'en';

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
      favorites = _readSet(prefs.getString(_favoritesKey));
      bookmarks = _readSet(prefs.getString(_bookmarksKey));
      recentlyViewed = _readList(prefs.getString(_recentKey));
      activities = _readMaps(prefs.getString(_activitiesKey));
      quizHistory = _readMaps(prefs.getString(_scoresKey));
      final prefsJson = prefs.getString(_prefsKey);
      if (prefsJson != null && prefsJson.isNotEmpty) {
        final map = json.decode(prefsJson) as Map<String, dynamic>;
        displayName = (map['display_name'] as String?) ?? displayName;
        themeMode = (map['theme_mode'] as String?) ?? themeMode;
        offlineOnly = (map['offline_only'] as bool?) ?? true;
        language = (map['language'] as String?) ?? language;
      }
      apiBaseUrl = prefs.getString(_apiUrlKey) ?? apiBaseUrl;
    } catch (_) {
      favorites = const {};
      bookmarks = const {};
      recentlyViewed = const [];
      activities = const [];
      quizHistory = const [];
    }
    _api = apiBaseUrl.trim().isEmpty ? null : ApiClient(apiBaseUrl);
    if (quizHistory.isNotEmpty) {
      bestScore = quizHistory.map((e) => (e['score'] as num?)?.toInt() ?? 0).reduce((a, b) => a > b ? a : b);
    }
    ready = true;
    notifyListeners();
    if (online) unawaited(syncFromApi());
  }

  Set<String> _readSet(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    if (raw.trim().startsWith('[')) return _backend.deserializeFavorites(raw);
    return (json.decode(raw) as List<dynamic>).map((e) => e as String).toSet();
  }

  List<String> _readList(String? raw) =>
      raw == null || raw.isEmpty ? const [] : List<String>.from(json.decode(raw) as List<dynamic>);

  List<Map<String, dynamic>> _readMaps(String? raw) =>
      raw == null || raw.isEmpty
          ? const []
          : (json.decode(raw) as List<dynamic>).cast<Map<String, dynamic>>();

  Future<void> _save(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<void> syncFromApi() async {
    final client = _api;
    if (client == null || offlineOnly) return;
    try {
      final remote = await client.get('/api/characters') as List<dynamic>;
      if (remote.isNotEmpty) {
        characters = remote
            .map((e) => StoryCharacter.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final remoteStories = await client.get('/api/stories') as List<dynamic>;
      if (remoteStories.isNotEmpty) {
        tales = remoteStories.map((e) => FolkTale.fromJson(e as Map<String, dynamic>)).toList();
      }
      final remoteQuiz = await client.get('/api/quiz') as List<dynamic>;
      if (remoteQuiz.isNotEmpty) {
        quizQuestions = remoteQuiz
            .map((e) => QuizQuestion.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      syncError = null;
      notifyListeners();
    } catch (e) {
      syncError = e.toString();
      notifyListeners();
    }
  }

  void _fireApi(Future<dynamic> Function(ApiClient) call) {
    final client = _api;
    if (client == null || offlineOnly) return;
    unawaited(call(client).catchError((_) {}));
  }

  List<String> get cultures => _backend.cultures(characters);

  List<String> get categories {
    final list = characters.map((c) => c.category).toSet().toList()..sort();
    return ['All', ...list];
  }

  static const traditionGroups = ['All', 'Epics', 'Mythology', 'Folklore', 'Regional Traditions'];

  static String traditionGroup(StoryCharacter c) {
    if (c.culture == 'Ramayana' || c.culture == 'Mahabharata') return 'Epics';
    if (c.culture == 'Greek Mythology' || c.culture == 'Japanese Mythology') return 'Mythology';
    if (c.culture == 'West African Folklore') return 'Folklore';
    return 'Regional Traditions';
  }

  List<StoryCharacter> filterCharacters(String query, String culture,
      [String category = 'All', String group = 'All']) {
    final q = query.trim().toLowerCase();
    return characters.where((c) {
      final matchesCulture = culture == 'All' || c.culture == culture;
      final matchesCategory = category == 'All' || c.category == category;
      final matchesGroup = group == 'All' || traditionGroup(c) == group;
      final storyText = talesForCharacter(c.id).map((t) => '${t.title} ${t.paragraphs.join(' ')}').join(' ');
      final haystack = [
        c.name, c.epithet, c.culture, c.region, c.era, c.category, c.summary,
        c.background, c.moral, c.traits.join(' '), storyText,
      ].join(' ').toLowerCase();
      return matchesCulture && matchesCategory && matchesGroup &&
          (q.isEmpty || haystack.contains(q));
    }).toList();
  }

  List<FolkTale> searchTales(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List.unmodifiable(tales);
    return tales.where((t) {
      final character = characterById(t.characterId);
      return '${t.title} ${t.culture} ${t.moral} ${t.paragraphs.join(' ')} ${character?.name ?? ''}'
          .toLowerCase()
          .contains(q);
    }).toList();
  }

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

  List<StoryCharacter> get featuredCharacters => characters.take(4).toList();

  List<StoryCharacter> get recentCharacters => recentlyViewed
      .map(characterById)
      .whereType<StoryCharacter>()
      .take(6)
      .toList();

  List<StoryCharacter> get favoriteCharacters => characters
      .where((character) => favorites.contains(character.id))
      .toList();

  List<FolkTale> get bookmarkedTales =>
      tales.where((tale) => bookmarks.contains(tale.id)).toList();

  bool isFavorite(String id) => favorites.contains(id);
  bool isBookmarked(String id) => bookmarks.contains(id);

  void _addActivity(String type, String targetId, String detail) {
    final entry = {
      'activity_type': type,
      'target_id': targetId,
      'detail': detail,
      'created_at': DateTime.now().toIso8601String(),
    };
    activities = [entry, ...activities].take(50).toList();
    unawaited(_save(_activitiesKey, json.encode(activities)));
    _fireApi((api) => api.post('/api/activities', {
          'profile': 'guest',
          ...entry,
        }));
  }

  Future<void> recordView(String characterId) async {
    recentlyViewed = [characterId, ...recentlyViewed.where((id) => id != characterId)].take(10).toList();
    notifyListeners();
    await _save(_recentKey, json.encode(recentlyViewed));
    _fireApi((api) => api.post('/api/recent', {'profile': 'guest', 'character_id': characterId}));
    _addActivity('view', characterId, 'Viewed character profile');
  }

  Future<void> recordTaleRead(String storyId) async {
    _addActivity('read', storyId, 'Read traditional story');
  }

  Future<void> toggleFavorite(String id) async {
    final next = Set<String>.from(favorites);
    final added = next.add(id);
    if (!added) next.remove(id);
    favorites = next;
    notifyListeners();
    await _save(_favoritesKey, json.encode(next.toList()..sort()));
    if (added) {
      _addActivity('favorite', id, 'Added character favorite');
      _fireApi((api) => api.post('/api/favorites', {'profile': 'guest', 'character_id': id}));
    } else {
      _fireApi((api) => api.delete('/api/favorites', {'profile': 'guest', 'character_id': id}));
    }
  }

  Future<void> toggleBookmark(String id) async {
    final next = Set<String>.from(bookmarks);
    final added = next.add(id);
    if (!added) next.remove(id);
    bookmarks = next;
    notifyListeners();
    await _save(_bookmarksKey, json.encode(next.toList()..sort()));
    if (added) {
      _addActivity('bookmark', id, 'Bookmarked story');
      _fireApi((api) => api.post('/api/bookmarks', {'profile': 'guest', 'story_id': id}));
    } else {
      _fireApi((api) => api.delete('/api/bookmarks', {'profile': 'guest', 'story_id': id}));
    }
  }

  Map<String, dynamic> submitQuiz(Map<String, int> answers) {
    final score = _backend.scoreQuiz(quizQuestions, answers);
    final total = quizQuestions.length;
    final feedback = quizQuestions.map((q) {
      final given = answers[q.id];
      return {
        'id': q.id,
        'correct': given == q.answerIndex,
        'answer_index': q.answerIndex,
        'explanation': q.explanation,
      };
    }).toList();
    final percent = total == 0 ? 0 : score * 100 ~/ total;
    final entry = {
      'score': score,
      'total': total,
      'percentage': percent,
      'percent': percent,
      'taken_at': DateTime.now().toIso8601String(),
    };
    quizHistory = [entry, ...quizHistory].take(20).toList();
    if (score > bestScore) bestScore = score;
    notifyListeners();
    unawaited(_save(_scoresKey, json.encode(quizHistory)));
    _addActivity('quiz', '$score/$total', 'Completed quiz');
    _fireApi((api) => api.post('/api/quiz/submit', {'profile': 'guest', 'answers': answers}));
    return {...entry, 'results': feedback};
  }

  Future<void> updatePreferences({
    String? name,
    String? theme,
    bool? offline,
    String? lang,
    String? apiUrl,
  }) async {
    if (name != null) displayName = name;
    if (theme != null) themeMode = theme;
    if (offline != null) offlineOnly = offline;
    if (lang != null) language = lang;
    if (apiUrl != null) {
      apiBaseUrl = apiUrl.trim();
      _api = apiBaseUrl.isEmpty ? null : ApiClient(apiBaseUrl);
      await _save(_apiUrlKey, apiBaseUrl);
    }
    notifyListeners();
    final prefsMap = {
      'display_name': displayName,
      'theme_mode': themeMode,
      'offline_only': offlineOnly,
      'language': language,
    };
    await _save(_prefsKey, json.encode(prefsMap));
    _fireApi((api) => api.post('/api/preferences', {'profile': 'guest', ...prefsMap}));
    if (online) unawaited(syncFromApi());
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
