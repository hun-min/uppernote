import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TogglService {
  String? _apiToken;
  static const String baseUrl = 'https://api.track.toggl.com/api/v9';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _apiToken = prefs.getString('toggl_token');
  }

  Future<void> setApiToken(String token) async {
    _apiToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('toggl_token', token);
  }

  bool get isConnected => _apiToken != null && _apiToken!.isNotEmpty;

  String get _authHeader => 'Basic ${base64Encode(utf8.encode('$_apiToken:api_token'))}';

  Future<String?> startTimer(String description) async {
    if (!isConnected) return null;

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/time_entries'),
        headers: {
          'Authorization': _authHeader,
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'description': description,
          'created_with': 'uppernote',
          'start': DateTime.now().toIso8601String(),
          'duration': -1,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['id'].toString();
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Token expired');
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<void> stopTimer(String togglId) async {
    if (!isConnected) return;

    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/time_entries/$togglId/stop'),
        headers: {
          'Authorization': _authHeader,
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception('Token expired');
      }
    } catch (e) {
      // Ignore errors on stop
    }
  }

  Future<int> getTotalDuration(String description) async {
    if (!isConnected) return 0;

    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 30));

    final response = await http.get(
      Uri.parse('$baseUrl/me/time_entries?start_date=${startDate.toIso8601String()}&end_date=${now.toIso8601String()}'),
      headers: {'Authorization': _authHeader},
    );

    if (response.statusCode == 200) {
      final List entries = jsonDecode(response.body);
      int total = 0;
      for (var entry in entries) {
        if (entry['description'] == description && entry['duration'] > 0) {
          total += entry['duration'] as int;
        }
      }
      return total;
    }
    return 0;
  }
}
