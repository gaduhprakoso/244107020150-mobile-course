import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/notes/data/local/db.dart';
import '../features/notes/data/local/post.dart';
import '../features/notes/data/prefs.dart';
import '../features/notes/data/repositories/note_repository_impl.dart';
import '../features/notes/data/sync.dart';
import '../features/notes/domain/entities/note.dart';
import '../features/notes/domain/repositories/note_repository.dart';
import '../features/notes/domain/usecases/get_notes.dart';

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(openDb: openNotesDb);
});

final getNotesProvider = Provider<GetNotes>((ref) {
  return GetNotes(ref.watch(noteRepositoryProvider));
});

final notesProvider = FutureProvider<List<Note>>((ref) async {
  final result = await ref.watch(getNotesProvider).call();
  if (result.failure != null) throw Exception(result.failure!.message);
  return result.notes;
}, retry: (retryCount, error) => null);

final noteByIdProvider = FutureProvider.family<Note?, int>((ref, id) async {
  final result = await ref.watch(noteRepositoryProvider).fetchNoteById(id);
  if (result.failure != null) throw Exception(result.failure!.message);
  return result.note;
}, retry: (retryCount, error) => null);

final dirtyCountProvider = FutureProvider<int>((ref) {
  return ref.watch(noteRepositoryProvider).countDirty();
});

final prefsRepositoryProvider = Provider<PrefsRepository>(
  (ref) => PrefsRepository(),
);

final darkModeProvider = AsyncNotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

final lastOpenedProvider = FutureProvider<String?>((ref) {
  return ref.watch(prefsRepositoryProvider).getLastOpened();
});

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(prefsRepositoryProvider).getDarkMode();

  Future<void> toggle() async {
    final next = !(state.value ?? false);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}

final forceOfflineProvider = NotifierProvider<ForceOfflineNotifier, bool>(
  ForceOfflineNotifier.new,
);

class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final postsProvider = FutureProvider<List<Post>>((ref) async {
  final cached = await readCachedPosts();
  if (cached.isEmpty && !ref.read(forceOfflineProvider)) {
    unawaited(_refreshPostsInBackground(ref));
  }
  return cached;
});

final refreshPostsProvider = FutureProvider<void>((ref) async {
  if (ref.read(forceOfflineProvider)) return;
  final fresh = await fetchPostsFromNetwork();
  await writeCachedPosts(fresh);
  ref.invalidate(postsProvider);
});

Future<void> _refreshPostsInBackground(Ref ref) async {
  try {
    final fresh = await fetchPostsFromNetwork();
    await writeCachedPosts(fresh);
    ref.invalidate(postsProvider);
  } catch (_) {
    // Keep the empty cache available for an explicit user retry.
  }
}

/// Demo only: this simulates server acknowledgement without uploading notes.
Future<int> syncNotes(NoteRepository repo) async {
  final dirtyCount = await repo.countDirty();
  if (dirtyCount == 0) return 0;
  await Future.delayed(const Duration(seconds: 1));
  await repo.markAllSynced();
  return dirtyCount;
}
