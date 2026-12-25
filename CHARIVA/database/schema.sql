PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS characters (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  epithet TEXT NOT NULL,
  culture TEXT NOT NULL,
  region TEXT NOT NULL,
  era TEXT NOT NULL,
  category TEXT NOT NULL,
  summary TEXT NOT NULL,
  background TEXT NOT NULL DEFAULT '',
  cultural_significance TEXT NOT NULL DEFAULT '',
  interesting_facts TEXT NOT NULL DEFAULT '[]',
  traits TEXT NOT NULL DEFAULT '[]',
  moral TEXT NOT NULL,
  accent TEXT NOT NULL,
  emblem TEXT NOT NULL,
  image TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS stories (
  id TEXT PRIMARY KEY,
  character_id TEXT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  culture TEXT NOT NULL,
  reading_minutes INTEGER NOT NULL DEFAULT 3,
  paragraphs TEXT NOT NULL DEFAULT '[]',
  moral TEXT NOT NULL,
  image TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS quiz_questions (
  id TEXT PRIMARY KEY,
  prompt TEXT NOT NULL,
  options TEXT NOT NULL,
  answer_index INTEGER NOT NULL,
  character_id TEXT NOT NULL,
  explanation TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS favorites (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  profile_id TEXT NOT NULL DEFAULT 'guest',
  character_id TEXT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(profile_id, character_id)
);

CREATE TABLE IF NOT EXISTS bookmarks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  profile_id TEXT NOT NULL DEFAULT 'guest',
  story_id TEXT NOT NULL REFERENCES stories(id) ON DELETE CASCADE,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(profile_id, story_id)
);

CREATE TABLE IF NOT EXISTS quiz_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  profile_id TEXT NOT NULL DEFAULT 'guest',
  score INTEGER NOT NULL,
  total INTEGER NOT NULL,
  taken_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_activities (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  profile_id TEXT NOT NULL DEFAULT 'guest',
  activity_type TEXT NOT NULL,
  target_id TEXT NOT NULL DEFAULT '',
  detail TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS recently_viewed (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  profile_id TEXT NOT NULL DEFAULT 'guest',
  character_id TEXT NOT NULL,
  viewed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_preferences (
  profile_id TEXT PRIMARY KEY,
  display_name TEXT NOT NULL DEFAULT 'Guest Explorer',
  theme_mode TEXT NOT NULL DEFAULT 'system',
  offline_only INTEGER NOT NULL DEFAULT 0,
  language TEXT NOT NULL DEFAULT 'en'
);

CREATE INDEX IF NOT EXISTS idx_stories_character ON stories(character_id);
CREATE INDEX IF NOT EXISTS idx_favorites_profile ON favorites(profile_id);
CREATE INDEX IF NOT EXISTS idx_bookmarks_profile ON bookmarks(profile_id);
CREATE INDEX IF NOT EXISTS idx_scores_profile ON quiz_scores(profile_id);
CREATE INDEX IF NOT EXISTS idx_activities_profile ON user_activities(profile_id);
CREATE INDEX IF NOT EXISTS idx_recent_profile ON recently_viewed(profile_id);

INSERT OR IGNORE INTO user_preferences(profile_id) VALUES ('guest');
