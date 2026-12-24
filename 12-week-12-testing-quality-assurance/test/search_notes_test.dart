import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/search_notes.dart';

void main() {
  final notes = [
    Note(title: 'Flutter Dasar', updatedAt: DateTime(2026)),
    Note(title: 'Belajar SQLite', updatedAt: DateTime(2026)),
  ];
  const search = SearchNotes();

  group('SearchNotes', () {
    test('mencari judul tanpa membedakan kapital', () {
      // Arrange
      const query = 'FLUTTER';

      // Act
      final result = search(notes, query);

      // Assert
      expect(result.map((note) => note.title), ['Flutter Dasar']);
    });

    test('query kosong menampilkan semua catatan', () {
      // Arrange
      const query = '  ';

      // Act
      final result = search(notes, query);

      // Assert
      expect(result, hasLength(2));
    });

    test('query tak cocok tidak mengembalikan catatan', () {
      // Arrange
      const query = 'tidak ada';

      // Act
      final result = search(notes, query);

      // Assert
      expect(result, isEmpty);
    });
  });
}
