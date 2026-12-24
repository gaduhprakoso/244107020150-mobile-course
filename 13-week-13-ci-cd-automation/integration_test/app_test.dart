import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/notes_page.dart';
import 'package:week5_offline_notes/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Notes app end-to-end', () {
    testWidgets('adds a note and finds it using title search', (tester) async {
      // Arrange
      app.main();
      await tester.pumpAndSettle();

      final title = 'Week 12 ${DateTime.now().microsecondsSinceEpoch}';

      // Act: create a note through the actual application UI.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        title,
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-body-field')),
        'Integration test body',
      );
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Assert: created note appears in the list.
      final noteInList = find.descendant(
        of: find.byType(ListView),
        matching: find.text(title),
      );
      expect(noteInList, findsOneWidget);

      // Act: filter notes using the search bar.
      final searchField = find.byKey(const ValueKey('note-search-field'));
      await tester.tap(searchField);
      await tester.pumpAndSettle();
      await tester.enterText(searchField, title);
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Assert: filtered list still displays the matching note.
      expect(noteInList, findsOneWidget);
      expect(find.byType(NotesPage), findsOneWidget);
    });
  });
}
