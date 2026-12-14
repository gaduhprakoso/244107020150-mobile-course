# AI-Assisted Development Log — Week 9 (`week5_offline_notes`)

**Nama:** Gaduh Prakoso  
**NIM:** 244107020150  
**Proyek:** `week5_offline_notes`  
**Fitur:** Pencarian Judul Catatan (*Real-time Search*) & *Empty State*

---

## 1. Prompt Inti & Konteks (Praktikum 1 & 2 — Formula 5 Slot)

### Prompt Mentah yang Dikirim ke AI

    Peran: Senior Flutter developer.

    Konteks:
    - Arsitektur: Clean Architecture / feature-first (presentation -> domain <- data), state management Riverpod, database lokal SQLite.
    - Versi package (pubspec.yaml):
      flutter_riverpod: ^3.4.3
      sqflite: ^2.4.4+1
      shared_preferences: ^2.5.6
      dio: ^5.11.1
      go_router: ^18.0.2
    - Struktur folder lib/:
      lib/core/ (failure.dart, providers.dart)
      lib/features/notes/data/ (local/, models/, repositories/, prefs.dart, sync.dart)
      lib/features/notes/domain/ (entities/, repositories/, usecases/)
      lib/features/notes/presentation/ (pages/, providers/, widgets/)
      lib/main.dart, lib/routes.dart
    - Entity & Kontrak Repository (JANGAN UBAH FILE INI):

    class Note {
      const Note({
        this.id,
        required this.title,
        this.body = '',
        required this.updatedAt,
        this.dirty = false,
      });

      final int? id;
      final String title;
      final String body;
      final DateTime updatedAt;
      final bool dirty;
    }

    abstract class NoteRepository {
      Future<({List<Note> notes, Failure? failure})> fetchNotes();
      Future<({Note? note, Failure? failure})> fetchNoteById(int id);
      Future<({Note? note, Failure? failure})> addNote({
        required String title,
        String body = '',
      });
      Future<Failure?> updateNote(
        int id, {
        required String title,
        required String body,
      });
      Future<Failure?> deleteNote(int id);
      Future<int> countDirty();
      Future<void> markAllSynced();
    }

    Tugas: Tambahkan fitur pencarian judul notes (search judul notes) lengkap dengan tampilan empty state jika hasil pencarian tidak ditemukan.

    Batas:
    - Jangan ubah arsitektur atau kontrak NoteRepository yang sudah ada.
    - Jangan panggil SQLite langsung dari widget; pastikan layer domain/ bebas dari import Flutter, Dio, atau SQLite.
    - Maksimal 80 baris kode per file baru atau ubahan.

    Output:
    - Kode implementasi (use case filter di domain/usecases/, provider/notifier di presentation/providers/, dan UI search + empty state di presentation/).
    - 3 test case (minimal 1 unit test sukses, 1 unit test query kosong/tidak cocok, dan 1 widget test untuk empty state).
    - Penjelasan singkat cara mengujinya.

---

## 2. Output Awal AI (Generate Fitur)

AI menghasilkan perubahan pada 5 file berikut untuk menambahkan fitur pencarian judul catatan:

1. **`lib/features/notes/domain/usecases/search_notes.dart`** (+13 baris) — *Use case* murni `SearchNotes` dengan normalisasi `.trim().toLowerCase()`:

       import '../entities/note.dart';

       class SearchNotes {
         const SearchNotes();

         List<Note> call(List<Note> notes, String query) {
           final normalizedQuery = query.trim().toLowerCase();
           if (normalizedQuery.isEmpty) return List<Note>.of(notes);
           return notes
               .where((note) => note.title.toLowerCase().contains(normalizedQuery))
               .toList();
         }
       }

2. **`lib/features/notes/presentation/providers/notes_providers.dart`** (+24 baris) — Penambahan `searchNotesProvider`, `NoteSearchQueryNotifier`, `noteSearchQueryProvider`, dan `filteredNotesProvider`.
3. **`lib/features/notes/presentation/pages/notes_page.dart`** (+79 -49 baris) — Penambahan `TextField` pencarian (`ValueKey('note-search-field')`) serta tampilan *empty state* `'Tidak ada catatan yang cocok'` ketika hasil filter kosong.
4. **`test/search_notes_test.dart`** (+22 baris) — Unit test untuk pencarian *case-insensitive*, query spasi/kosong, dan query tidak cocok.
5. **`test/note_search_widget_test.dart`** (+31 baris) — Widget test untuk memverifikasi munculnya *empty state* saat judul catatan tidak cocok.

---

## 3. AI Challenge: Prompt Review & Hasil Temuan (Bagian 6)

### Prompt Review yang Dikirim ke AI

    Review kode search Flutter ini sebagai senior dev.
    Konteks: feature-first (presentation->domain<-data), Riverpod, SQLite + Dio.
    Fokus: kebenaran, arsitektur, test. Abaikan style.
    Beri 3 temuan + level blocker/saran + alasan.

### Output Review Mentah dari AI

> Saya tidak menemukan blocker. Tiga saran:
>
> 1. **Saran — sinkronisasi query dengan field.** `noteSearchQueryProvider` menyimpan query selama `ProviderScope` hidup, sedangkan `TextField` tidak dikontrol oleh state tersebut. Jika halaman dibuat ulang dalam scope yang sama, daftar bisa tetap terfilter sementara field kosong. Pertimbangkan menyinkronkan controller dengan query atau mereset query pada lifecycle halaman. Lihat `notes_providers.dart` dan `notes_page.dart`.
> 2. **Saran — pertimbangkan skala data.** Setiap perubahan teks memfilter dan membuat daftar baru dari seluruh notes secara sinkron di UI isolate. Ini wajar untuk daftar kecil, tetapi bisa terasa lambat jika jumlah catatan membesar; ukur performa sebelum mempertimbangkan debounce atau pencarian yang lebih sesuai untuk dataset besar. Lihat `search_notes.dart`.
> 3. **Saran — tambah tes alur UI positif.** Tes widget hanya memeriksa empty state. Tes unit sudah memverifikasi pencocokan, tetapi belum menguji bahwa hasil cocok tampil di UI dan menghapus query mengembalikan semua catatan. Tambahkan tes widget untuk kedua interaksi itu agar wiring provider dan tampilan ikut terjaga. Lihat `note_search_widget_test.dart`.

---

## 4. Tabel Keputusan (Terima / Refactor / Tolak)

| Item / Saran AI | Keputusan | Alasan Teknis & Bukti |
| :--- | :--- | :--- |
| `search_notes.dart` (Output Awal) | **Terima** | Murni Dart tanpa import Flutter/SQLite/Dio (terbukti via `Select-String` kosong), mendukung *case-insensitive*, dan lolos unit test. |
| `notes_providers.dart` (Output Awal) | **Terima** | Memisahkan state query (`NoteSearchQueryNotifier`) dan hasil filter (`filteredNotesProvider`) tanpa menyentuh database secara langsung dari UI. |
| `notes_page.dart` (Output Awal) | **Terima + Refactor** | Method `build()` awal terlalu panjang (>80 baris) karena UI search, badge sync, dan list body digabung. Dipecah menjadi widget privat kecil (`_DirtySyncBadge`, `_NoteSearchBar`, dan `_NotesBody`). |
| `search_notes_test.dart` & `note_search_widget_test.dart` | **Terima** | Mencakup test *case-insensitive*, query kosong, query tidak cocok, dan *widget test* untuk *empty state* (`flutter test`: 7 passed). |
| **Saran Review #1:** Sinkronisasi state query dengan `TextField` | **Terima** | Valid secara teknis: jika halaman dibuat ulang dalam `ProviderScope` yang sama, `TextField` tanpa sinkronisasi akan terlihat kosong sementara daftar tetap terfilter. |
| **Saran Review #3:** Tambah tes widget alur UI positif & reset query | **Terima** | Melengkapi cakupan pengujian integrasi antara input `TextField`, `filteredNotesProvider`, dan tampilan `NoteTile`. |
| **Saran Review #2:** Debounce & optimasi skala dataset besar di `search_notes.dart` | **Tolak** | Aplikasi ini adalah catatan offline lokal berskala kecil–menengah yang seluruh datanya sudah dimuat di memori (`notesProvider`). Menambah debounce/isolate hanya menambah kompleksitas kode dan latensi UX tanpa kebutuhan nyata. |

---

## 5. Bukti Verifikasi (`analyze`, `format`, `test`, `Select-String`)

- **Static Analysis (`flutter analyze`)**: `No issues found!`
- **Code Formatting (`dart format --set-exit-if-changed lib test`)**: Lolos tanpa perubahan format (exit code `0`).
- **Automated Testing (`flutter test --reporter expanded`)**: `00:13 +7: All tests passed!` (seluruh 7 test lulus).
- **Audit Ketergantungan Layer (`Select-String`)**:
  - `Select-String -Path "lib\features\notes\domain\**\*.dart" -Pattern "flutter|sqflite|dio"` -> Output kosong (0 pelanggaran import lintas layer di `domain/`).
  - `Select-String -Path "lib\features\notes\presentation\**\*.dart" -Pattern "sqflite|openNotesDb"` -> Hanya ditemukan pada DI `notes_providers.dart:12` (`return NoteRepositoryImpl(openDb: openNotesDb);`), 0 pemanggilan database di UI widget (`pages/` maupun `widgets/`).

---

## 6. Refleksi

1. **Kelemahan / Temuan Kode AI yang Dibuktikan:** Pada kode awal, AI menumpuk seluruh komponen UI baru ke dalam satu method `build()` di `notes_page.dart` sehingga melanggar batas keterbacaan fungsi (>80 baris), serta tidak menyinkronkan nilai `TextField` dengan state `noteSearchQueryProvider` (terkonfirmasi kembali pada Saran Review #1).
2. **Prompt Paling Membantu:** Prompt 5 Slot yang menyertakan struktur folder `lib/`, versi `pubspec.yaml`, dan kontrak `NoteRepository` secara eksplisit. Batasan *"layer domain/ bebas dari import Flutter, Dio, atau SQLite"* berhasil mencegah AI membuat halusinasi import lintas layer.
3. **Refactor yang Dilakukan:** Memecah `NotesPage.build()` menjadi komponen widget privat kecil (`_DirtySyncBadge`, `_NoteSearchBar`, `_NotesBody`) agar setiap fungsi ringkas, modular, dan mudah dirawat.
4. **Keputusan Terima/Tolak Paling Sulit:** Menolak saran optimasi skala dataset besar dan debounce pada `SearchNotes` (Saran Review #2) agar logika domain tetap sederhana sebagai *pure synchronous function*, mudah diuji, dan terhindar dari *over-engineering* untuk kebutuhan catatan lokal.