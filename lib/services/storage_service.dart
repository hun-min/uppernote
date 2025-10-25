import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';
import '../models/timer_entry.dart';

class StorageService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'uppernote.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes(
            id TEXT PRIMARY KEY,
            title TEXT,
            content TEXT,
            createdAt TEXT,
            updatedAt TEXT,
            estimatedMinutes INTEGER,
            actualMinutes INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE timer_entries(
            id TEXT PRIMARY KEY,
            noteId TEXT,
            startTime TEXT,
            endTime TEXT,
            durationSeconds INTEGER,
            togglId TEXT
          )
        ''');
      },
    );
  }

  Future<List<Note>> getNotes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('notes', orderBy: 'updatedAt DESC');
    return maps.map((map) => Note.fromJson(map)).toList();
  }

  Future<void> saveNote(Note note) async {
    final db = await database;
    final json = note.toJson();
    json.remove('estimatedMinutes');
    json.remove('actualMinutes');
    await db.insert('notes', json, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
    await db.delete('timer_entries', where: 'noteId = ?', whereArgs: [id]);
  }

  Future<void> saveTimerEntry(TimerEntry entry) async {
    final db = await database;
    await db.insert('timer_entries', entry.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<TimerEntry>> getTimerEntries(String noteId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('timer_entries', where: 'noteId = ?', whereArgs: [noteId]);
    return maps.map((map) => TimerEntry.fromJson(map)).toList();
  }
}
