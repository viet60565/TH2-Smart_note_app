import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class NoteStorageService {
  static const String _notesKey = 'smart_notes_data';

  // Singleton pattern
  static final NoteStorageService _instance = NoteStorageService._internal();
  factory NoteStorageService() => _instance;
  NoteStorageService._internal();

  SharedPreferences? _prefs;

  // Initialize SharedPreferences
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // Get all notes from storage
  Future<List<Note>> getAllNotes() async {
    await init();
    final String? notesJson = _prefs!.getString(_notesKey);

    if (notesJson == null || notesJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> notesList = jsonDecode(notesJson) as List<dynamic>;
      return notesList
          .map((json) => Note.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If parsing fails, return empty list
      return [];
    }
  }

  // Save all notes to storage
  Future<bool> _saveAllNotes(List<Note> notes) async {
    await init();
    final String notesJson = jsonEncode(
      notes.map((note) => note.toJson()).toList(),
    );
    return _prefs!.setString(_notesKey, notesJson);
  }

  // Save or update a single note
  Future<bool> saveNote(Note note) async {
    final List<Note> notes = await getAllNotes();
    final int index = notes.indexWhere((n) => n.id == note.id);

    if (index >= 0) {
      // Update existing note
      notes[index] = note;
    } else {
      // Add new note at the beginning
      notes.insert(0, note);
    }

    return _saveAllNotes(notes);
  }

  // Delete a note by ID
  Future<bool> deleteNote(String noteId) async {
    final List<Note> notes = await getAllNotes();
    notes.removeWhere((note) => note.id == noteId);
    return _saveAllNotes(notes);
  }

  // Get a single note by ID
  Future<Note?> getNoteById(String noteId) async {
    final List<Note> notes = await getAllNotes();
    try {
      return notes.firstWhere((note) => note.id == noteId);
    } catch (e) {
      return null;
    }
  }

  // Clear all notes (for testing purposes)
  Future<bool> clearAllNotes() async {
    await init();
    return _prefs!.remove(_notesKey);
  }
}
