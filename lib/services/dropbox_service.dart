import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class DropboxService {
  String? _accessToken;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _accessToken = prefs.getString('dropbox_token');
  }

  Future<void> setAccessToken(String token) async {
    _accessToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dropbox_token', token);
  }

  bool get isConnected => _accessToken != null && _accessToken!.isNotEmpty;

  Future<void> backupNote(Note note) async {
    if (!isConnected) return;

    try {
      final response = await http.post(
        Uri.parse('https://content.dropboxapi.com/2/files/upload'),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Dropbox-API-Arg': jsonEncode({
            'path': '/uppernote/${note.id}.json',
            'mode': 'overwrite',
            'autorename': false,
          }),
          'Content-Type': 'application/octet-stream',
        },
        body: jsonEncode(note.toJson()),
      );

      if (response.statusCode == 401) {
        throw Exception('Token expired');
      } else if (response.statusCode != 200) {
        throw Exception('Dropbox backup failed: ${response.body}');
      }
    } catch (e) {
      throw Exception('Dropbox error: $e');
    }
  }

  Future<void> backupAllNotes(List<Note> notes) async {
    if (!isConnected) return;
    for (var note in notes) {
      await backupNote(note);
    }
  }

  Future<List<Note>> restoreNotes() async {
    if (!isConnected) return [];

    try {
      final response = await http.post(
        Uri.parse('https://api.dropboxapi.com/2/files/list_folder'),
        headers: {
          'Authorization': 'Bearer $_accessToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'path': '/uppernote'}),
      );

      if (response.statusCode == 401) {
        throw Exception('Token expired');
      } else if (response.statusCode == 409) {
        return [];
      } else if (response.statusCode != 200) {
        return [];
      }

      final data = jsonDecode(response.body);
      List<Note> notes = [];

      for (var entry in data['entries']) {
        if (entry['name'].endsWith('.json')) {
          final noteResponse = await http.post(
            Uri.parse('https://content.dropboxapi.com/2/files/download'),
            headers: {
              'Authorization': 'Bearer $_accessToken',
              'Dropbox-API-Arg': jsonEncode({'path': entry['path_display']}),
            },
          );

          if (noteResponse.statusCode == 200) {
            notes.add(Note.fromJson(jsonDecode(noteResponse.body)));
          }
        }
      }

      return notes;
    } catch (e) {
      throw Exception('Dropbox error: $e');
    }
  }
}
