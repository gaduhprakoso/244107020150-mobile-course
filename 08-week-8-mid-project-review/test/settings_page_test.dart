import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week5_offline_notes/app/providers.dart';
import 'package:week5_offline_notes/features/notes/data/prefs.dart';
import 'package:week5_offline_notes/features/notes/presentation/pages/setting_page.dart';

class FakePrefsRepository implements PrefsRepository {
  FakePrefsRepository({this.failMarkOpened = false});

  final bool failMarkOpened;
  bool _darkMode = false;
  String? _lastOpened = '2026-12-14 16:00';

  @override
  Future<bool> getDarkMode() async => _darkMode;

  @override
  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
  }

  @override
  Future<String?> getLastOpened() async => _lastOpened;

  @override
  Future<void> markOpenedNow() async {
    if (failMarkOpened) throw StateError('Storage rusak');
    _lastOpened = '2026-12-14 16:05';
  }
}

void main() {
  testWidgets('SettingsPage menampilkan status dan dapat toggle mode gelap', (
    tester,
  ) async {
    final fakeRepo = FakePrefsRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsRepositoryProvider.overrideWithValue(fakeRepo)],
        child: const MaterialApp(home: SettingsPage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('2026-12-14 16:05'), findsOneWidget);

    final switchFinder = find.byKey(const Key('dark_mode_switch'));
    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);
  });

  testWidgets('SettingsPage menampilkan pesan error jika getLastOpened gagal', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsRepositoryProvider.overrideWithValue(FakePrefsRepository()),
          lastOpenedProvider.overrideWith((ref) async {
            throw StateError('Storage rusak');
          }),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal memuat:'), findsOneWidget);
  });

  testWidgets('SettingsPage menampilkan error saat menyimpan waktu dibuka', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsRepositoryProvider.overrideWithValue(
            FakePrefsRepository(failMarkOpened: true),
          ),
        ],
        child: const MaterialApp(home: SettingsPage()),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.textContaining('Gagal memperbarui status:'), findsOneWidget);
  });
}
