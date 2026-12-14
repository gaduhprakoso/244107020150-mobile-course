import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:week5_offline_notes/core/failure.dart';
import 'package:week5_offline_notes/features/notes/data/repositories/note_repository_impl.dart';

class _NoRowsDatabase implements Database {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #update || invocation.memberName == #delete) {
      return Future<int>.value(0);
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  final repository = NoteRepositoryImpl(openDb: () async => _NoRowsDatabase());

  test('update mengembalikan failure saat catatan tidak ditemukan', () async {
    final result = await repository.updateNote(42, title: 'Judul', body: 'Isi');

    expect(result, isA<LocalFailure>());
  });

  test('delete mengembalikan failure saat catatan tidak ditemukan', () async {
    final result = await repository.deleteNote(42);

    expect(result, isA<LocalFailure>());
  });
}
