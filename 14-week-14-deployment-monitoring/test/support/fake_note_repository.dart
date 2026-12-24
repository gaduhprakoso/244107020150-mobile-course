import 'package:week5_offline_notes/core/failure.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/repositories/note_repository.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository({
    Iterable<Note> notes = const [],
    this.fetchFailure,
    this.addFailure,
  }) : _notes = notes.toList();

  final List<Note> _notes;
  final Failure? fetchFailure;
  final Failure? addFailure;
  int addCallCount = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async =>
      (notes: List<Note>.unmodifiable(_notes), failure: fetchFailure);

  @override
  Future<({Note? note, Failure? failure})> fetchNoteById(int id) async =>
      (note: _notes.where((note) => note.id == id).firstOrNull, failure: null);

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    addCallCount++;
    if (addFailure != null) return (note: null, failure: addFailure);

    final note = Note(
      id: (_notes.length + 1),
      title: title,
      body: body,
      updatedAt: DateTime(2026),
      dirty: true,
    );
    _notes.add(note);
    return (note: note, failure: null);
  }

  @override
  Future<Failure?> updateNote(
    int id, {
    required String title,
    required String body,
  }) async {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index == -1) return null;
    _notes[index] = Note(
      id: id,
      title: title,
      body: body,
      updatedAt: DateTime(2026),
      dirty: true,
    );
    return null;
  }

  @override
  Future<Failure?> deleteNote(int id) async {
    _notes.removeWhere((note) => note.id == id);
    return null;
  }

  @override
  Future<int> countDirty() async => _notes.where((note) => note.dirty).length;

  @override
  Future<void> markAllSynced() async {}
}
