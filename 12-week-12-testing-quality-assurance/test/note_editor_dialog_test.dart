import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/features/notes/presentation/widgets/note_editor_dialog.dart';

void main() {
  group('NoteEditorDialog validation', () {
    testWidgets('menolak judul kosong', (tester) async {
      // Arrange
      await _pumpEditor(tester, (_) {});
      await tester.tap(find.text('Simpan'));

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Judul wajib diisi'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('menolak judul yang hanya berisi spasi', (tester) async {
      // Arrange
      await _pumpEditor(tester, (_) {});
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        '   ',
      );

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Judul wajib diisi'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('menerima body kosong dan body berisi spasi sebagai opsional', (
      tester,
    ) async {
      // Arrange
      NoteDraft? savedDraft;
      await _pumpEditor(tester, (draft) => savedDraft = draft);
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        'Judul valid',
      );

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(savedDraft?.title, 'Judul valid');
      expect(savedDraft?.body, '');

      // Arrange another draft with whitespace-only body.
      await _pumpEditor(tester, (draft) => savedDraft = draft);
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        'Judul valid',
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-body-field')),
        '   ',
      );

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(savedDraft?.body, '');
    });

    testWidgets('trim judul dan isi pada input valid', (tester) async {
      // Arrange
      NoteDraft? savedDraft;
      await _pumpEditor(tester, (draft) => savedDraft = draft);
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        '  Judul valid  ',
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-body-field')),
        '  Isi valid  ',
      );

      // Act
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      // Assert
      expect(savedDraft?.title, 'Judul valid');
      expect(savedDraft?.body, 'Isi valid');
    });
  });
}

Future<void> _pumpEditor(
  WidgetTester tester,
  void Function(NoteDraft?) onComplete,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              final draft = await NoteEditorDialog.show(
                context,
                dialogTitle: 'Catatan baru',
              );
              onComplete(draft);
            },
            child: const Text('Buka editor'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Buka editor'));
  await tester.pumpAndSettle();
}
