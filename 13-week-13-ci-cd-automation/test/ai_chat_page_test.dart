import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week5_offline_notes/core/ai_service.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/ai_chat_page.dart';
import 'package:week5_offline_notes/features/notes/presentation/providers/ai_chat_providers.dart';

class _FakeAiService extends AiService {
  @override
  Stream<String> askStream(String userPrompt) async* {
    if (userPrompt == 'error') {
      throw Exception('Layanan AI sedang sibuk/offline.');
    }
    yield 'Halo, ';
    yield 'ini respons streaming AI.';
  }
}

void main() {
  group('AiChatPage', () {
    testWidgets('menampilkan respons streaming dan error dengan jelas', (
      tester,
    ) async {
      // Arrange
      await tester.pumpWidget(
        ProviderScope(
          overrides: [aiServiceProvider.overrideWithValue(_FakeAiService())],
          child: const MaterialApp(home: AiChatPage()),
        ),
      );

      // Act
      expect(
        find.text('Tanyakan ide atau ringkasan catatan ke AI'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('ai-chat-input')),
        'halo',
      );
      await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Halo, ini respons streaming AI.'), findsOneWidget);

      // Act: the fake service produces a deterministic error for this prompt.
      await tester.enterText(
        find.byKey(const ValueKey('ai-chat-input')),
        'error',
      );
      await tester.tap(find.byKey(const ValueKey('ai-chat-send')));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Layanan AI Sibuk'), findsOneWidget);
    });
  });
}
