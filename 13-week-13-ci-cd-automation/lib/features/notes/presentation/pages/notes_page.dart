import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/note.dart';
import '../providers/notes_providers.dart';
import '../widgets/note_editor_dialog.dart';
import '../widgets/note_tile.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final draft = await NoteEditorDialog.show(
      context,
      dialogTitle: 'Catatan baru',
    );
    if (draft == null || !context.mounted) return;

    final result = await ref
        .read(noteRepositoryProvider)
        .addNote(title: draft.title, body: draft.body);
    if (!context.mounted) return;
    if (result.failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result.failure!.message)));
      return;
    }
    if (result.note == null) {
      throw StateError('Repository tidak mengembalikan catatan atau failure.');
    }
    ref.invalidate(notesProvider);
    ref.invalidate(dirtyCountProvider);
  }

  Future<void> _deleteNote(
    BuildContext context,
    WidgetRef ref,
    int id,
    String title,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan "$title" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (shouldDelete != true || !context.mounted) return;

    final failure = await ref.read(noteRepositoryProvider).deleteNote(id);
    if (!context.mounted) return;
    if (failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
      return;
    }
    ref.invalidate(notesProvider);
    ref.invalidate(dirtyCountProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(filteredNotesProvider);
    final query = ref.watch(noteSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Offline'),
        actions: [
          IconButton(
            key: const ValueKey('btn-open-ai-chat'),
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Asisten AI',
            onPressed: () => context.push('/ai-chat'),
          ),
          const _DirtySyncBadge(),
        ],
      ),
      body: Column(
        children: [
          const _NoteSearchBar(),
          Expanded(
            child: RepaintBoundary(
              child: _NotesBody(
                notes: notes,
                query: query,
                onDelete: (id, title) => _deleteNote(context, ref, id, title),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNote(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _DirtySyncBadge extends ConsumerWidget {
  const _DirtySyncBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dirtyCount = ref.watch(dirtyCountProvider);
    return dirtyCount.maybeWhen(
      data: (count) => count > 0
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Badge(
                label: Text('$count'),
                child: const Icon(Icons.sync_problem),
              ),
            )
          : const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Icon(Icons.cloud_done),
            ),
      orElse: () => const SizedBox(width: 40, height: 40),
    );
  }
}

class _NoteSearchBar extends ConsumerWidget {
  const _NoteSearchBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        key: const ValueKey('note-search-field'),
        onChanged: (value) =>
            ref.read(noteSearchQueryProvider.notifier).setQuery(value),
        decoration: const InputDecoration(
          labelText: 'Cari judul catatan',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}

class _NotesBody extends ConsumerWidget {
  const _NotesBody({
    required this.notes,
    required this.query,
    required this.onDelete,
  });

  final AsyncValue<List<Note>> notes;
  final String query;
  final void Function(int id, String title) onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return notes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Gagal memuat catatan: $error'),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => ref.invalidate(notesProvider),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
      data: (items) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(notesProvider);
          await ref.read(notesProvider.future);
        },
        child: items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 400,
                    child: Center(
                      child: Text(
                        query.trim().isEmpty
                            ? 'Belum ada catatan'
                            : 'Tidak ada catatan yang cocok',
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final note = items[index];
                  return NoteTile(
                    note: note,
                    onTap: note.id == null
                        ? null
                        : () => context.push('/note/${note.id}'),
                    onDelete: note.id == null
                        ? null
                        : () => onDelete(note.id!, note.title),
                  );
                },
              ),
      ),
    );
  }
}
