import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/domain/usecases/search_notes.dart';

void main() {
  final notes = [
    Note(title: 'Flutter Dasar', updatedAt: DateTime(2026)),
    Note(title: 'Belajar SQLite', updatedAt: DateTime(2026)),
  ];
  const search = SearchNotes();

  test('mencari judul tanpa membedakan kapital', () {
    expect(search(notes, 'FLUTTER').map((note) => note.title), [
      'Flutter Dasar',
    ]);
  });

  test('query kosong menampilkan semua dan query tak cocok kosong', () {
    expect(search(notes, '  '), hasLength(2));
    expect(search(notes, 'tidak ada'), isEmpty);
  });
}
