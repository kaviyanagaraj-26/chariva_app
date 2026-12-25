import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient(this.baseUrl);

  final String baseUrl;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  Uri _uri(String path, [Map<String, String>? query]) {
    final clean = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final endpoint = '$clean$path';
    return Uri.parse(endpoint).replace(queryParameters: query);
  }

  Future<dynamic> get(String path, [Map<String, String>? query]) async {
    final response = await http.get(_uri(path, query)).timeout(const Duration(seconds: 8));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    }
    throw ApiException('HTTP ${response.statusCode}');
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final response = await http
        .post(_uri(path), headers: {'Content-Type': 'application/json'}, body: json.encode(body))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    }
    throw ApiException('HTTP ${response.statusCode}');
  }

  Future<dynamic> delete(String path, [Map<String, String>? query]) async {
    final response = await http.delete(_uri(path, query)).timeout(const Duration(seconds: 8));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    }
    throw ApiException('HTTP ${response.statusCode}');
  }
}

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => 'ApiException: $message';
}
