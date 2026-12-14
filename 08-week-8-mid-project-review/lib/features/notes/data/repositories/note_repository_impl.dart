import 'package:sqflite/sqflite.dart';

import '../../../../core/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({required this._openDb});

  final Future<Database> Function() _openDb;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    try {
      final db = await _openDb();
      final rows = await db.query('notes', orderBy: 'updated_at DESC, id DESC');
      final notes = rows
          .map((row) => NoteModel.fromMap(row).toEntity())
          .toList();
      return (notes: notes, failure: null);
    } catch (error) {
      return (
        notes: const <Note>[],
        failure: LocalFailure('Gagal membaca catatan: $error'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> fetchNoteById(int id) async {
    try {
      final db = await _openDb();
      final rows = await db.query('notes', where: 'id = ?', whereArgs: [id]);
      return (
        note: rows.isEmpty ? null : NoteModel.fromMap(rows.first).toEntity(),
        failure: null,
      );
    } catch (error) {
      return (
        note: null,
        failure: LocalFailure('Gagal membaca catatan: $error'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    try {
      final db = await _openDb();
      final now = DateTime.now();
      final id = await db.insert(
        'notes',
        NoteModel(
          title: title,
          body: body,
          updatedAt: now,
          dirty: true,
        ).toMap(),
      );
      return (
        note: Note(
          id: id,
          title: title,
          body: body,
          updatedAt: now,
          dirty: true,
        ),
        failure: null,
      );
    } catch (error) {
      return (
        note: null,
        failure: LocalFailure('Gagal menyimpan catatan: $error'),
      );
    }
  }

  @override
  Future<Failure?> updateNote(
    int id, {
    required String title,
    required String body,
  }) async {
    try {
      final db = await _openDb();
      final affected = await db.update(
        'notes',
        {
          'title': title,
          'body': body,
          'updated_at': DateTime.now().toIso8601String(),
          'dirty': 1,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      if (affected == 0) {
        return const LocalFailure('Catatan tidak ditemukan.');
      }
      return null;
    } catch (error) {
      return LocalFailure('Gagal memperbarui catatan: $error');
    }
  }

  @override
  Future<Failure?> deleteNote(int id) async {
    try {
      final db = await _openDb();
      final affected = await db.delete(
        'notes',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (affected == 0) {
        return const LocalFailure('Catatan tidak ditemukan.');
      }
      return null;
    } catch (error) {
      return LocalFailure('Gagal menghapus catatan: $error');
    }
  }

  @override
  Future<int> countDirty() async {
    final db = await _openDb();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM notes WHERE dirty = 1',
    );
    return (rows.first['c'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<void> markAllSynced() async {
    final db = await _openDb();
    await db.update('notes', {'dirty': 0}, where: 'dirty = 1');
  }
}
