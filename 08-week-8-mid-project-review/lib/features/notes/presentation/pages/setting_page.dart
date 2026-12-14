import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  Object? _markOpenedError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_markOpened);
  }

  Future<void> _markOpened() async {
    try {
      await ref.read(prefsRepositoryProvider).markOpenedNow();
      if (!mounted) return;
      ref.invalidate(lastOpenedProvider);
    } catch (error) {
      if (!mounted) return;
      setState(() => _markOpenedError = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = ref.watch(darkModeProvider);
    final lastOpened = ref.watch(lastOpenedProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            key: const Key('dark_mode_switch'),
            title: const Text('Mode gelap'),
            value: darkMode.value ?? false,
            onChanged: darkMode.isLoading
                ? null
                : (_) => ref.read(darkModeProvider.notifier).toggle(),
          ),
          ListTile(
            title: const Text('Terakhir dibuka'),
            subtitle: lastOpened.when(
              data: (value) => Text(value ?? '-'),
              loading: () => const Text('Memuat...'),
              error: (err, _) => Text('Gagal memuat: $err'),
            ),
          ),
          if (_markOpenedError != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Gagal memperbarui status: $_markOpenedError'),
            ),
          if (darkMode.hasError)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: ${darkMode.error}'),
            ),
        ],
      ),
    );
  }
}
