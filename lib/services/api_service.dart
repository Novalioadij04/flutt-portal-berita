import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // For Android emulator: http://10.0.2.2:8000/api
  // For Windows/local: http://127.0.0.1:8000/api
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  Future<List<News>> fetchNews() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/news'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        List items = [];
        if (data is Map) {
          items = data['data'] ?? [];
        } else if (data is List) {
          items = data;
        }
        return items
            .map((e) => News.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Failed to load news: ${res.statusCode}');
    } catch (e) {
      throw Exception('Error fetching news: $e');
    }
  }

  Future<News> fetchNewsDetail(int id) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/news/$id'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return News.fromJson(data);
      }
      throw Exception('Failed to load news detail: ${res.statusCode}');
    } catch (e) {
      throw Exception('Error fetching news detail: $e');
    }
  }

  Future<void> postComment(int newsId, String token, String isi) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/news/$newsId/comments'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: json.encode({'isi': isi}),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 201 && res.statusCode != 200) {
        throw Exception('Failed to post comment: ${res.body}');
      }
    } catch (e) {
      throw Exception('Error posting comment: $e');
    }
  }

  Future<News> postNews(
    String judul,
    String isi,
    String token, {
    String? gambar,
  }) async {
    try {
      final body = {'judul': judul, 'isi': isi};
      if (gambar != null) body['gambar'] = gambar;

      final res = await http
          .post(
            Uri.parse('$baseUrl/news'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: json.encode(body),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = json.decode(res.body);
        // API might return created object under 'data' or as object directly
        final obj = data is Map && data['data'] != null ? data['data'] : data;
        return News.fromJson(obj as Map<String, dynamic>);
      }

      throw Exception('Failed to post news: ${res.statusCode} ${res.body}');
    } catch (e) {
      throw Exception('Error posting news: $e');
    }
  }

  Future<String> login(String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final token = data['token'] ?? data['access_token'] ?? '';
        if (token.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('api_token', token);
          return token;
        }
        throw Exception('Token not found in response');
      }

      throw Exception('Login failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  Future<String?> getStoredToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('api_token');
  }

  Future<String> register(
    String name,
    String email,
    String password,
    String passwordConfirmation,
  ) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'name': name,
              'email': email,
              'password': password,
              'password_confirmation': passwordConfirmation,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = json.decode(res.body);
        final token = data['token'] ?? data['access_token'] ?? '';
        if (token.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('api_token', token);
          return token;
        }
        throw Exception('Token not found in response');
      }

      throw Exception('Register failed: ${res.statusCode} ${res.body}');
    } catch (e) {
      throw Exception('Error during register: $e');
    }
  }
}
