import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/features/notes/domain/entities/note.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week5_offline_notes/features/notes/presentation/providers/notes_providers.dart';

void main() {
  testWidgets('empty state tampil saat judul tak cocok', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notesProvider.overrideWith(
            (ref) async => [Note(title: 'Flutter', updatedAt: DateTime(2026))],
          ),
          dirtyCountProvider.overrideWith((ref) async => 0),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('note-search-field')),
      'SQLite',
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada catatan yang cocok'), findsOneWidget);
    expect(find.text('Flutter'), findsNothing);
  });
}
