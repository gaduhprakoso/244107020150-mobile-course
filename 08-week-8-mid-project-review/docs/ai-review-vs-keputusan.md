# Verifikasi Review AI vs Keputusan

## 1. Prompt Awal Review AI

> Review PR Flutter ini sebagai senior Flutter dev.  
> Konteks: feature-first Clean Architecture (presentation -> domain <- data),
> Riverpod, GoRouter, SQLite + Dio.  
> Fokus: kebenaran, arsitektur, dan test. Abaikan style.  
> Berikan 5 temuan teratas + level (blocker/saran) + alasan + usulan potongan
> kode perbaikan.

## 2. Output Awal 5 Temuan AI

1. **Blocker — Sync menandai catatan bersih tanpa mengirimkannya ke server.**
   `syncNotes` hanya menunggu lalu memanggil `markAllSynced`, sedangkan UI
   menyatakan catatan tersinkron.
2. **Blocker — Empty state posts tidak bisa di-refresh.** `RefreshIndicator`
   hanya mengelilingi daftar yang berisi item; kegagalan fetch awal juga tidak
   ditampilkan kepada pengguna.
3. **Saran — Presentation bergantung langsung pada implementasi data.** Provider
   presentation membuat `NoteRepositoryImpl` dan `PostsPage` mengimpor fungsi
   data sync.
4. **Saran — Kegagalan `markOpenedNow` tidak ditangani.** Future yang dijalankan
   dari `initState` dapat berakhir sebagai exception yang tidak tertangani.
5. **Saran — Update/delete menganggap operasi tanpa baris terdampak berhasil.**
   Nilai jumlah baris dari SQLite diabaikan.

## 3. Tabel Verifikasi: Usulan AI vs Keputusan Final

| No | Temuan AI & Level | Bukti Verifikasi di Codebase | Keputusan (Diterima / Ditolak) | Alasan Teknis |
|---|---|---|---|---|
| 1 | Sync tanpa upload — **Blocker** | Implementasi `syncNotes` tetap hanya menghitung dirty notes, menunggu, lalu memanggil `markAllSynced`; sekarang didokumentasikan eksplisit sebagai demo di [`app/providers.dart`](../lib/app/providers.dart#L100). | **Ditolak** | Kode sumber sebelumnya sudah menyebut server disimulasikan dan upload nyata sebagai pekerjaan project nyata. Untuk lingkup review mid-project ini, mengganti simulasi dengan API sync sungguhan akan memperluas kontrak dan memerlukan endpoint serta kebijakan konflik yang belum tersedia. Tidak ada perubahan perilaku sync yang diterapkan. |
| 2 | Empty state posts tidak bisa dicoba ulang — **Blocker** | Empty state sekarang ada di `ListView` dengan `AlwaysScrollableScrollPhysics`, di dalam `RefreshIndicator`; refresh menampilkan SnackBar jika request gagal. Lihat [`posts_page.dart`](../lib/features/notes/presentation/pages/posts_page.dart#L72) dan test gesture/error di [`widget_test.dart`](../test/widget_test.dart#L100). | **Diterima** | Sebelumnya tidak ada scrollable/refresh saat cache kosong, sehingga pengguna tidak dapat memicu retry manual. Test kini menjalankan pull-to-refresh dan memastikan kegagalan terlihat. |
| 3 | Presentation mengimpor implementasi data — **Saran** | Sebelumnya `notes_providers.dart` mengimpor DB dan `NoteRepositoryImpl`, sementara `PostsPage` mengimpor `data/sync.dart`. Wiring konkret kini berada di composition module [`app/providers.dart`](../lib/app/providers.dart#L1); pencarian pada `lib/features/notes/presentation` tidak lagi menemukan import `data/`. | **Diterima** | Memindahkan wiring ke composition root menghilangkan dependensi langsung presentation pada SQLite, repository konkret, dan fungsi data sync. UI tetap menggunakan provider yang mengekspos kontrak/use case. |
| 4 | Error saat menyimpan waktu dibuka tidak ditangani — **Saran** | [`setting_page.dart`](../lib/features/notes/presentation/pages/setting_page.dart#L21) menangkap error operasi dan menampilkan status kegagalan. Test khusus ada di [`settings_page_test.dart`](../test/settings_page_test.dart#L77). | **Diterima** | Sebelumnya future fire-and-forget dapat melempar uncaught exception. Error kini disimpan pada state widget dan ditampilkan; test memakai repository palsu yang gagal. |
| 5 | Update/delete mengabaikan jumlah baris terdampak — **Saran** | [`note_repository_impl.dart`](../lib/features/notes/data/repositories/note_repository_impl.dart#L90) dan [`baris 114`](../lib/features/notes/data/repositories/note_repository_impl.dart#L114) memeriksa nilai `affected`, lalu mengembalikan `LocalFailure` jika nol. Test untuk kedua operasi ada di [`note_repository_impl_test.dart`](../test/note_repository_impl_test.dart#L1). | **Diterima** | SQLite mengembalikan nol saat ID tidak ditemukan; hasil tersebut sekarang tidak lagi disamarkan sebagai sukses. Test menggunakan database palsu yang mengembalikan nol untuk update dan delete. |

## 4. Bukti Verifikasi Mesin (`flutter analyze` & `flutter test`)

Perintah dijalankan dari `08-week-8-mid-project-review` setelah menerapkan
temuan yang berstatus **Diterima**. Temuan No. 1 yang **Ditolak** tidak
diterapkan.

```text
> flutter analyze
Analyzing 08-week-8-mid-project-review...
No issues found! (ran in 8.8s)

> flutter test
...
+10: All tests passed!
```
