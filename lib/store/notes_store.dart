import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

/// In-memory note list backed by a JSON blob in SharedPreferences.
class NotesStore extends ChangeNotifier {
  static const _key = 'mininotes.v1.notes';

  final List<Note> _notes = [];
  bool loaded = false;

  int get totalCount => _notes.length;

  /// Pinned first, then most recently touched first.
  List<Note> visible(String query) {
    final q = query.trim().toLowerCase();
    final all = [..._notes]..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    if (q.isEmpty) return all;
    return all
        .where((n) =>
            n.title.toLowerCase().contains(q) ||
            n.body.toLowerCase().contains(q))
        .toList();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      _seed();
      await _persist();
    } else {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _notes
          ..clear()
          ..addAll(list
              .map((e) => Note.fromJson(e as Map<String, dynamic>))
              .toList());
      } catch (_) {
        _seed();
      }
    }
    loaded = true;
    notifyListeners();
  }

  Note createNote() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final note = Note(
      id: 'n$now${(_notes.length % 97)}',
      title: '',
      body: '',
      createdAt: now,
      updatedAt: now,
    );
    _notes.add(note);
    _persist();
    notifyListeners();
    return note;
  }

  void update(Note note) {
    note.updatedAt = DateTime.now().millisecondsSinceEpoch;
    _persist();
    notifyListeners();
  }

  /// Removes and returns the note so the caller can offer undo.
  Note? deleteById(String id) {
    final i = _notes.indexWhere((n) => n.id == id);
    if (i < 0) return null;
    final removed = _notes.removeAt(i);
    _persist();
    notifyListeners();
    return removed;
  }

  void restore(Note note) {
    _notes.add(note);
    _persist();
    notifyListeners();
  }

  void togglePin(Note note) {
    note.pinned = !note.pinned;
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_notes.map((n) => n.toJson()).toList()),
    );
  }

  void _seed() {
    final now = DateTime.now().millisecondsSinceEpoch;
    Note n(String title, String body, {bool pinned = false, int ageMin = 0}) =>
        Note(
          id: 'seed${title.hashCode}',
          title: title,
          body: body,
          pinned: pinned,
          createdAt: now - ageMin * 60000,
          updatedAt: now - ageMin * 60000,
        );

    _notes.addAll([
      n(
        'welcome.txt',
        '# welcome to mininotes\n'
            '\n'
            'a tiny terminal-flavored notebook\n'
            'for people who live in the shell.\n'
            '\n'
            '## how it works\n'
            '- tap [ +_ ] to create a note (\$ touch)\n'
            '- long-press a note for actions\n'
            '- type in the grep bar to filter\n'
            '- everything auto-saves on-device\n'
            '\n'
            'no accounts. no cloud. just text.',
        pinned: true,
        ageMin: 30,
      ),
      n(
        'shell cheatsheet',
        '# shell cheatsheet\n'
            '\n'
            '\$ grep -rn "todo" ./src\n'
            '\$ find . -name "*.dart" -mtime -1\n'
            '\$ git log --oneline -15\n'
            '\$ jq ".items[].name" data.json\n'
            '\$ tar -xzvf archive.tar.gz\n'
            '\$ lsof -i :8080\n'
            '\$ ssh -L 5432:localhost:5432 host',
        ageMin: 1440,
      ),
      n(
        'standup notes',
        'yesterday:\n'
            '- shipped the retry queue fix\n'
            '\n'
            'today:\n'
            '- review auth PRs\n'
            '- write migration for events table\n'
            '\n'
            'blockers: none',
        ageMin: 2880,
      ),
    ]);
  }
}
