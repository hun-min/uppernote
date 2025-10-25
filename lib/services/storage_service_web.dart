import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import '../models/timer_entry.dart';

class StorageService {
  Future<List<Note>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final notesJson = prefs.getStringList('notes') ?? [];
    return notesJson.map((json) => Note.fromJson(jsonDecode(json))).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> saveNote(Note note) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await getNotes();
    notes.removeWhere((n) => n.id == note.id);
    notes.add(note);
    await prefs.setStringList('notes', notes.map((n) => jsonEncode(n.toJson())).toList());
  }

  Future<void> deleteNote(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final notes = await getNotes();
    notes.removeWhere((n) => n.id == id);
    await prefs.setStringList('notes', notes.map((n) => jsonEncode(n.toJson())).toList());
    
    final entries = await getTimerEntries(id);
    for (var entry in entries) {
      await prefs.remove('timer_${entry.id}');
    }
  }

  Future<void> saveTimerEntry(TimerEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('timer_${entry.id}', jsonEncode(entry.toJson()));
  }

  Future<List<TimerEntry>> getTimerEntries(String noteId) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('timer_'));
    List<TimerEntry> entries = [];
    for (var key in keys) {
      final json = prefs.getString(key);
      if (json != null) {
        final entry = TimerEntry.fromJson(jsonDecode(json));
        if (entry.noteId == noteId) entries.add(entry);
      }
    }
    return entries;
  }
}
