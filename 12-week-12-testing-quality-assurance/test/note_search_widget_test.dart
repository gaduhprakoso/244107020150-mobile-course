import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/failure.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week5_offline_notes/features/notes/presentation/providers/notes_providers.dart';

import 'support/fake_note_repository.dart';

void main() {
  group('NotesPage', () {
    testWidgets('menampilkan empty state ketika belum ada catatan', (
      tester,
    ) async {
      // Arrange
      final repository = FakeNoteRepository();
      await _pumpNotesPage(tester, repository);

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Belum ada catatan'), findsOneWidget);
    });

    testWidgets('menolak judul kosong tanpa memanggil repository', (
      tester,
    ) async {
      // Arrange
      final repository = FakeNoteRepository();
      await _pumpNotesPage(tester, repository);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Judul wajib diisi'), findsOneWidget);
      expect(repository.addCallCount, 0);
    });

    testWidgets('menampilkan error fetch dan tidak menyamarkannya sebagai '
        'empty state', (tester) async {
      // Arrange
      final repository = FakeNoteRepository(
        fetchFailure: const LocalFailure('database gagal dibaca'),
      );
      await _pumpNotesPage(tester, repository);

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.textContaining('database gagal dibaca'), findsOneWidget);
      expect(find.text('Belum ada catatan'), findsNothing);
    });

    testWidgets('mencari catatan berdasarkan judul', (tester) async {
      // Arrange
      final repository = FakeNoteRepository(
        notes: [
          Note(id: 1, title: 'Flutter Dasar', updatedAt: DateTime(2026)),
          Note(id: 2, title: 'Belajar SQLite', updatedAt: DateTime(2026)),
        ],
      );
      await _pumpNotesPage(tester, repository);
      await tester.pumpAndSettle();

      // Act
      await tester.enterText(
        find.byKey(const ValueKey('note-search-field')),
        'SQLite',
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Belajar SQLite'), findsOneWidget);
      expect(find.text('Flutter Dasar'), findsNothing);
    });

    testWidgets('menambahkan catatan valid dan menampilkan hasilnya', (
      tester,
    ) async {
      // Arrange
      final repository = FakeNoteRepository();
      await _pumpNotesPage(tester, repository);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        '  Catatan baru  ',
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-body-field')),
        '  Isi catatan  ',
      );

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(repository.addCallCount, 1);
      expect(find.text('Catatan baru'), findsOneWidget);
      expect(find.text('Isi catatan'), findsNothing);
      expect(repository.notes.single.title, 'Catatan baru');
      expect(repository.notes.single.body, 'Isi catatan');
    });
  });
}

Future<void> _pumpNotesPage(
  WidgetTester tester,
  FakeNoteRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        noteRepositoryProvider.overrideWithValue(repository),
        dirtyCountProvider.overrideWith((ref) async => 0),
      ],
      child: const MaterialApp(home: NotesPage()),
    ),
  );
}
