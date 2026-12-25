#include <winsock2.h>
#include <ws2tcpip.h>
#include <sqlite3.h>

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#pragma comment(lib, "ws2_32.lib")

namespace {

std::string jsonEscape(const std::string& s) {
  std::string out;
  out.reserve(s.size() + 8);
  for (unsigned char c : s) {
    switch (c) {
      case '"': out += "\\\""; break;
      case '\\': out += "\\\\"; break;
      case '\n': out += "\\n"; break;
      case '\r': out += "\\r"; break;
      case '\t': out += "\\t"; break;
      default:
        if (c < 0x20) {
          char buf[8];
          std::snprintf(buf, sizeof(buf), "\\u%04x", c);
          out += buf;
        } else {
          out += static_cast<char>(c);
        }
    }
  }
  return out;
}

std::string urlDecode(const std::string& s) {
  std::string out;
  for (size_t i = 0; i < s.size(); ++i) {
    if (s[i] == '%' && i + 2 < s.size() && std::isxdigit(s[i + 1]) && std::isxdigit(s[i + 2])) {
      auto hex = [](char c) { return std::isdigit(c) ? c - '0' : std::tolower(c) - 'a' + 10; };
      out += static_cast<char>(hex(s[i + 1]) * 16 + hex(s[i + 2]));
      i += 2;
    } else if (s[i] == '+') {
      out += ' ';
    } else {
      out += s[i];
    }
  }
  return out;
}

std::string sqlQuote(const std::string& s) {
  std::string out = "'";
  for (char c : s) {
    if (c == '\'') out += "''";
    else out += c;
  }
  out += "'";
  return out;
}

std::string lower(std::string s) {
  std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return std::tolower(c); });
  return s;
}

std::string trim(const std::string& s) {
  size_t a = s.find_first_not_of(" \t\r\n");
  if (a == std::string::npos) return "";
  size_t b = s.find_last_not_of(" \t\r\n");
  return s.substr(a, b - a + 1);
}

std::string jsonField(const std::string& body, const std::string& key) {
  const std::string needle = "\"" + key + "\"";
  size_t pos = body.find(needle);
  if (pos == std::string::npos) return "";
  pos = body.find(':', pos + needle.size());
  if (pos == std::string::npos) return "";
  pos = body.find_first_not_of(" \t\r\n", pos + 1);
  if (pos == std::string::npos) return "";
  if (body.compare(pos, 4, "null") == 0) return "";
  if (body[pos] == '"') {
    std::string out;
    for (size_t i = pos + 1; i < body.size(); ++i) {
      if (body[i] == '\\' && i + 1 < body.size()) {
        char n = body[i + 1];
        if (n == 'n') out += '\n';
        else if (n == 'r') out += '\r';
        else if (n == 't') out += '\t';
        else out += n;
        ++i;
      } else if (body[i] == '"') {
        break;
      } else {
        out += body[i];
      }
    }
    return out;
  }
  size_t end = body.find_first_of(",}\r\n ", pos);
  return body.substr(pos, end == std::string::npos ? std::string::npos : end - pos);
}

std::string queryParam(const std::string& query, const std::string& key) {
  size_t pos = 0;
  while (pos < query.size()) {
    size_t amp = query.find('&', pos);
    std::string part = query.substr(pos, amp == std::string::npos ? std::string::npos : amp - pos);
    size_t eq = part.find('=');
    if (eq != std::string::npos && part.substr(0, eq) == key) {
      return urlDecode(part.substr(eq + 1));
    }
    if (amp == std::string::npos) break;
    pos = amp + 1;
  }
  return "";
}

std::string queryJson(sqlite3* db, const std::string& sql) {
  sqlite3_stmt* stmt = nullptr;
  if (sqlite3_prepare_v2(db, sql.c_str(), -1, &stmt, nullptr) != SQLITE_OK) {
    return "{\"error\":\"" + jsonEscape(sqlite3_errmsg(db)) + "\"}";
  }
  std::string out = "[";
  bool first = true;
  while (sqlite3_step(stmt) == SQLITE_ROW) {
    if (!first) out += ',';
    first = false;
    out += '{';
    int cols = sqlite3_column_count(stmt);
    for (int i = 0; i < cols; ++i) {
      if (i) out += ',';
      out += '"' + jsonEscape(sqlite3_column_name(stmt, i)) + "\":";
      int type = sqlite3_column_type(stmt, i);
      if (type == SQLITE_INTEGER) {
        out += std::to_string(sqlite3_column_int64(stmt, i));
      } else if (type == SQLITE_FLOAT) {
        out += std::to_string(sqlite3_column_double(stmt, i));
      } else if (type == SQLITE_NULL) {
        out += "null";
      } else {
        const unsigned char* text = sqlite3_column_text(stmt, i);
        out += '"' + jsonEscape(text ? reinterpret_cast<const char*>(text) : "") + '"';
      }
    }
    out += '}';
  }
  out += ']';
  sqlite3_finalize(stmt);
  return out;
}

int execSql(sqlite3* db, const std::string& sql) {
  char* err = nullptr;
  int rc = sqlite3_exec(db, sql.c_str(), nullptr, nullptr, &err);
  if (err) {
    std::cerr << "[db] " << err << "\n";
    sqlite3_free(err);
  }
  return rc;
}

struct Response {
  int status = 200;
  std::string body = "{}";
};

Response handle(const std::string& method, const std::string& path,
                const std::string& query, const std::string& body, sqlite3* db) {
  const std::string profile = queryParam(query, "profile");
  const std::string pid = profile.empty() ? "guest" : profile;
  Response res;

  if (path == "/api/health") {
    res.body = "{\"status\":\"ok\",\"service\":\"CHARIVA REST API\",\"database\":\"sqlite\"}";
    return res;
  }
  if (path == "/api/categories") {
    res.body = queryJson(db,
        "SELECT category AS name, COUNT(*) AS count FROM characters GROUP BY category ORDER BY category");
    return res;
  }
  if (path == "/api/cultures") {
    res.body = queryJson(db,
        "SELECT culture AS name, COUNT(*) AS count FROM characters GROUP BY culture ORDER BY culture");
    return res;
  }
  if (path == "/api/characters" && method == "GET") {
    const std::string search = lower(queryParam(query, "search"));
    const std::string culture = queryParam(query, "culture");
    const std::string category = queryParam(query, "category");
    std::string sql = "SELECT * FROM characters WHERE 1=1";
    if (!culture.empty() && culture != "All") sql += " AND culture=" + sqlQuote(culture);
    if (!category.empty() && category != "All") sql += " AND category=" + sqlQuote(category);
    if (!search.empty()) {
      std::string q = sqlQuote("%" + search + "%");
      sql += " AND (lower(name) LIKE " + q + " OR lower(culture) LIKE " + q +
             " OR lower(region) LIKE " + q + " OR lower(summary) LIKE " + q +
             " OR lower(traits) LIKE " + q + " OR lower(epithet) LIKE " + q + ")";
    }
    sql += " ORDER BY name";
    res.body = queryJson(db, sql);
    return res;
  }
  if (path.rfind("/api/characters/", 0) == 0) {
    const std::string id = sqlQuote(urlDecode(path.substr(16)));
    res.body = queryJson(db, "SELECT * FROM characters WHERE id=" + id);
    if (res.body == "[]") res.status = 404;
    return res;
  }
  if (path == "/api/stories" && method == "GET") {
    const std::string characterId = queryParam(query, "character_id");
    const std::string search = lower(queryParam(query, "search"));
    std::string sql = "SELECT * FROM stories WHERE 1=1";
    if (!characterId.empty()) sql += " AND character_id=" + sqlQuote(characterId);
    if (!search.empty()) {
      std::string q = sqlQuote("%" + search + "%");
      sql += " AND (lower(title) LIKE " + q + " OR lower(paragraphs) LIKE " + q + ")";
    }
    sql += " ORDER BY title";
    res.body = queryJson(db, sql);
    return res;
  }
  if (path.rfind("/api/stories/", 0) == 0) {
    const std::string id = sqlQuote(urlDecode(path.substr(13)));
    res.body = queryJson(db, "SELECT * FROM stories WHERE id=" + id);
    if (res.body == "[]") res.status = 404;
    return res;
  }
  if (path == "/api/quiz" && method == "GET") {
    res.body = queryJson(db, "SELECT * FROM quiz_questions ORDER BY id");
    return res;
  }
  if (path == "/api/quiz/submit" && method == "POST") {
    const std::string answers = jsonField(body, "answers");
    int correct = 0, total = 0;
    std::vector<std::string> feedback;
    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(db, "SELECT id,prompt,answer_index,explanation FROM quiz_questions ORDER BY id", -1, &stmt, nullptr) == SQLITE_OK) {
      while (sqlite3_step(stmt) == SQLITE_ROW) {
        std::string qid = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 0));
        int expected = sqlite3_column_int(stmt, 2);
        std::string explanation = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 3));
        std::string ans = jsonField(answers, qid);
        bool ok = !ans.empty() && std::atoi(ans.c_str()) == expected;
        ++total;
        if (ok) ++correct;
        feedback.push_back("{\"question_id\":\"" + jsonEscape(qid) + "\",\"correct\":" +
                           (ok ? "true" : "false") + ",\"answer_index\":" + std::to_string(expected) +
                           ",\"explanation\":\"" + jsonEscape(explanation) + "\"}");
      }
      sqlite3_finalize(stmt);
    }
    execSql(db, "INSERT INTO quiz_scores(profile_id,score,total) VALUES (" + sqlQuote(pid) +
               "," + std::to_string(correct) + "," + std::to_string(total) + ")");
    execSql(db, "INSERT INTO user_activities(profile_id,activity_type,target_id,detail) VALUES (" +
               sqlQuote(pid) + ",'quiz'," + sqlQuote(std::to_string(correct) + "/" + std::to_string(total)) +
               ",'Completed quiz')");
    res.body = "{\"score\":" + std::to_string(correct) + ",\"total\":" + std::to_string(total) +
               ",\"percent\":" + std::to_string(total ? correct * 100 / total : 0) +
               ",\"feedback\":[" + [&] { std::string s; for (size_t i = 0; i < feedback.size(); ++i) { if (i) s += ','; s += feedback[i]; } return s; }() + "]}";
    return res;
  }
  if (path == "/api/favorites") {
    if (method == "GET") {
      res.body = queryJson(db,
          "SELECT c.* FROM favorites f JOIN characters c ON c.id=f.character_id WHERE f.profile_id=" +
          sqlQuote(pid) + " ORDER BY f.created_at DESC");
      return res;
    }
    if (method == "POST") {
      const std::string id = jsonField(body, "character_id");
      if (id.empty()) { res.status = 400; res.body = "{\"error\":\"character_id required\"}"; return res; }
      execSql(db, "INSERT OR IGNORE INTO favorites(profile_id,character_id) VALUES (" +
                  sqlQuote(pid) + "," + sqlQuote(id) + ")");
      execSql(db, "INSERT INTO user_activities(profile_id,activity_type,target_id,detail) VALUES (" +
                  sqlQuote(pid) + ",'favorite'," + sqlQuote(id) + ",'Added character favorite')");
      res.status = 201;
      res.body = "{\"ok\":true}";
      return res;
    }
    if (method == "DELETE") {
      execSql(db, "DELETE FROM favorites WHERE profile_id=" + sqlQuote(pid) +
                  " AND character_id=" + sqlQuote(queryParam(query, "character_id")));
      res.body = "{\"ok\":true}";
      return res;
    }
  }
  if (path == "/api/bookmarks") {
    if (method == "GET") {
      res.body = queryJson(db,
          "SELECT s.* FROM bookmarks b JOIN stories s ON s.id=b.story_id WHERE b.profile_id=" +
          sqlQuote(pid) + " ORDER BY b.created_at DESC");
      return res;
    }
    if (method == "POST") {
      const std::string id = jsonField(body, "story_id");
      if (id.empty()) { res.status = 400; res.body = "{\"error\":\"story_id required\"}"; return res; }
      execSql(db, "INSERT OR IGNORE INTO bookmarks(profile_id,story_id) VALUES (" +
                  sqlQuote(pid) + "," + sqlQuote(id) + ")");
      execSql(db, "INSERT INTO user_activities(profile_id,activity_type,target_id,detail) VALUES (" +
                  sqlQuote(pid) + ",'bookmark'," + sqlQuote(id) + ",'Bookmarked story')");
      res.status = 201;
      res.body = "{\"ok\":true}";
      return res;
    }
    if (method == "DELETE") {
      execSql(db, "DELETE FROM bookmarks WHERE profile_id=" + sqlQuote(pid) +
                  " AND story_id=" + sqlQuote(queryParam(query, "story_id")));
      res.body = "{\"ok\":true}";
      return res;
    }
  }
  if (path == "/api/activities" && method == "GET") {
    res.body = queryJson(db,
        "SELECT * FROM user_activities WHERE profile_id=" + sqlQuote(pid) +
        " ORDER BY created_at DESC LIMIT 50");
    return res;
  }
  if (path == "/api/activities" && method == "POST") {
    execSql(db, "INSERT INTO user_activities(profile_id,activity_type,target_id,detail) VALUES (" +
                sqlQuote(pid) + "," + sqlQuote(jsonField(body, "activity_type")) + "," +
                sqlQuote(jsonField(body, "target_id")) + "," + sqlQuote(jsonField(body, "detail")) + ")");
    res.status = 201;
    res.body = "{\"ok\":true}";
    return res;
  }
  if (path == "/api/recent" && method == "GET") {
    res.body = queryJson(db,
        "SELECT c.* FROM recently_viewed r JOIN characters c ON c.id=r.character_id WHERE r.profile_id=" +
        sqlQuote(pid) + " GROUP BY c.id ORDER BY MAX(r.viewed_at) DESC LIMIT 10");
    return res;
  }
  if (path == "/api/recent" && method == "POST") {
    const std::string id = jsonField(body, "character_id");
    if (id.empty()) { res.status = 400; res.body = "{\"error\":\"character_id required\"}"; return res; }
    execSql(db, "DELETE FROM recently_viewed WHERE profile_id=" + sqlQuote(pid) +
                " AND character_id=" + sqlQuote(id));
    execSql(db, "INSERT INTO recently_viewed(profile_id,character_id) VALUES (" +
                sqlQuote(pid) + "," + sqlQuote(id) + ")");
    res.body = "{\"ok\":true}";
    return res;
  }
  if (path == "/api/scores" && method == "GET") {
    res.body = queryJson(db,
        "SELECT * FROM quiz_scores WHERE profile_id=" + sqlQuote(pid) +
        " ORDER BY taken_at DESC LIMIT 20");
    return res;
  }
  if (path == "/api/preferences") {
    if (method == "GET") {
      res.body = queryJson(db,
          "SELECT * FROM user_preferences WHERE profile_id=" + sqlQuote(pid));
      if (res.body == "[]") {
        execSql(db, "INSERT OR IGNORE INTO user_preferences(profile_id) VALUES (" + sqlQuote(pid) + ")");
        res.body = queryJson(db,
            "SELECT * FROM user_preferences WHERE profile_id=" + sqlQuote(pid));
      }
      return res;
    }
    if (method == "PUT" || method == "POST") {
      execSql(db, "INSERT OR IGNORE INTO user_preferences(profile_id) VALUES (" + sqlQuote(pid) + ")");
      std::string sql = "UPDATE user_preferences SET ";
      bool first = true;
      for (const char* key : {"display_name", "theme_mode", "language"}) {
        std::string val = jsonField(body, key);
        if (!val.empty()) {
          if (!first) sql += ",";
          first = false;
          sql += std::string(key) + "=" + sqlQuote(val);
        }
      }
      std::string offline = jsonField(body, "offline_only");
      if (!offline.empty() || !first) {
        if (!first) sql += ",";
        sql += "offline_only=";
        sql += (offline == "true" || offline == "1" ? "1" : "0");
      }
      sql += " WHERE profile_id=" + sqlQuote(pid);
      execSql(db, sql);
      res.body = queryJson(db, "SELECT * FROM user_preferences WHERE profile_id=" + sqlQuote(pid));
      return res;
    }
  }
  res.status = 404;
  res.body = "{\"error\":\"Not found\",\"path\":\"" + jsonEscape(path) + "\"}";
  return res;
}

void sendResponse(SOCKET client, const Response& res) {
  const std::string cors =
      "Access-Control-Allow-Origin: *\r\n"
      "Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS\r\n"
      "Access-Control-Allow-Headers: Content-Type\r\n";
  std::ostringstream ss;
  ss << "HTTP/1.1 " << res.status << " OK\r\n"
     << "Content-Type: application/json; charset=utf-8\r\n"
     << cors
     << "Content-Length: " << res.body.size() << "\r\n"
     << "Connection: close\r\n\r\n"
     << res.body;
  std::string out = ss.str();
  send(client, out.data(), static_cast<int>(out.size()), 0);
}

void serveClient(SOCKET client, sqlite3* db) {
  std::string request;
  char buf[4096];
  while (true) {
    int n = recv(client, buf, sizeof(buf), 0);
    if (n <= 0) break;
    request.append(buf, n);
    size_t headerEnd = request.find("\r\n\r\n");
    if (headerEnd == std::string::npos) continue;
    size_t lenPos = lower(request.substr(0, headerEnd)).find("content-length:");
    if (lenPos != std::string::npos) {
      size_t valueStart = request.find(':', lenPos) + 1;
      size_t contentLength = std::strtoul(request.c_str() + valueStart, nullptr, 10);
      if (request.size() < headerEnd + 4 + contentLength) continue;
      break;
    }
    break;
  }
  if (request.empty()) { closesocket(client); return; }
  std::istringstream firstLine(request.substr(0, request.find("\r\n")));
  std::string method, target, version;
  firstLine >> method >> target >> version;
  size_t qpos = target.find('?');
  std::string path = qpos == std::string::npos ? target : target.substr(0, qpos);
  std::string query = qpos == std::string::npos ? "" : target.substr(qpos + 1);
  size_t bodyStart = request.find("\r\n\r\n");
  std::string body = bodyStart == std::string::npos ? "" : request.substr(bodyStart + 4);

  Response res;
  if (method == "OPTIONS") {
    res.body = "{}";
  } else {
    res = handle(method, path, query, body, db);
  }
  sendResponse(client, res);
  closesocket(client);
}

}  // namespace

int main(int argc, char** argv) {
  std::string port = std::getenv("CHARIVA_PORT") ? std::getenv("CHARIVA_PORT") : "8081";
  if (argc > 1) port = argv[1];
  std::string dbPath = std::getenv("CHARIVA_DB") ? std::getenv("CHARIVA_DB") : "../database/chariva.db";
  if (argc > 2) dbPath = argv[2];
  const bool bindPublic = argc > 3 && std::string(argv[3]) == "--public";

  sqlite3* db = nullptr;
  if (sqlite3_open(dbPath.c_str(), &db) != SQLITE_OK) {
    std::cerr << "Failed to open SQLite database: " << dbPath << "\n";
    return 1;
  }
  execSql(db, "PRAGMA foreign_keys=ON;");
  {
    std::ifstream schema("../database/schema.sql");
    if (schema) {
      std::stringstream buffer;
      buffer << schema.rdbuf();
      execSql(db, buffer.str());
    }
  }

  WSADATA wsa;
  if (WSAStartup(MAKEWORD(2, 2), &wsa) != 0) {
    std::cerr << "WSAStartup failed\n";
    sqlite3_close(db);
    return 1;
  }
  SOCKET server = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
  if (server == INVALID_SOCKET) {
    std::cerr << "socket failed\n";
    WSACleanup();
    sqlite3_close(db);
    return 1;
  }
  int opt = 1;
  setsockopt(server, SOL_SOCKET, SO_REUSEADDR, reinterpret_cast<const char*>(&opt), sizeof(opt));
  sockaddr_in addr{};
  addr.sin_family = AF_INET;
  addr.sin_port = htons(static_cast<unsigned short>(std::atoi(port.c_str())));
  addr.sin_addr.s_addr = bindPublic ? INADDR_ANY : inet_addr("127.0.0.1");
  if (bind(server, reinterpret_cast<sockaddr*>(&addr), sizeof(addr)) == SOCKET_ERROR) {
    std::cerr << "bind failed on port " << port << "\n";
    closesocket(server);
    WSACleanup();
    sqlite3_close(db);
    return 1;
  }
  if (listen(server, 32) == SOCKET_ERROR) {
    std::cerr << "listen failed\n";
    closesocket(server);
    WSACleanup();
    sqlite3_close(db);
    return 1;
  }
  std::ofstream pidFile("../build/backend.pid");
  pidFile << GetCurrentProcessId();
  pidFile.close();

  std::cout << "CHARIVA REST API listening on " << (bindPublic ? "0.0.0.0" : "127.0.0.1")
            << ":" << port << " db=" << dbPath << std::endl;
  while (true) {
    SOCKET client = accept(server, nullptr, nullptr);
    if (client == INVALID_SOCKET) break;
    std::thread(serveClient, client, db).detach();
  }
  closesocket(server);
  WSACleanup();
  sqlite3_close(db);
  return 0;
}
