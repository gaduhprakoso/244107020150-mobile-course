import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failure.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/get_notes.dart';

import 'support/fake_note_repository.dart';

void main() {
  group('GetNotes', () {
    test('mengembalikan daftar yang diberikan repository', () async {
      // Arrange
      final repository = FakeNoteRepository(
        notes: [Note(title: 'Catatan', updatedAt: DateTime(2026, 9, 27))],
      );

      // Act
      final result = await GetNotes(repository).call();

      // Assert
      expect(result.failure, isNull);
      expect(result.notes, hasLength(1));
      expect(result.notes.first.title, 'Catatan');
    });

    test('meneruskan failure repository tanpa menyamarkannya', () async {
      // Arrange
      const failure = LocalFailure('db locked (simulasi)');
      final repository = FakeNoteRepository(fetchFailure: failure);

      // Act
      final result = await GetNotes(repository).call();

      // Assert
      expect(result.failure, same(failure));
      expect(result.notes, isEmpty);
    });
  });
}
