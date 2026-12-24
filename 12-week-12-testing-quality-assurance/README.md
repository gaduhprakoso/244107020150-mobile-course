## Week 12: Pengujian dan Jaminan Kualitas

Suite test mencakup:

- **Unit test `GetNotes`** dengan fake repository untuk hasil sukses dan
  kegagalan repository.
- **Unit test `SearchNotes`** untuk pencarian tanpa membedakan kapital, query
  kosong, dan judul yang tidak cocok.
- **Widget test editor catatan** untuk judul kosong/spasi yang ditolak,
  normalisasi `trim()` pada judul dan isi, serta isi opsional kosong.
- **Widget test `NotesPage`** untuk empty state, kegagalan fetch yang terlihat
  sebagai pesan error (bukan empty list), input judul tidak valid, pencarian,
  dan aksi tambah berhasil.
- **Integration test** di `integration_test/app_test.dart` menjalankan aplikasi,
  menambah catatan melalui UI, memverifikasi daftar, dan mencari judulnya.

Test menggunakan fake repository dan tidak membutuhkan koneksi HTTP. Jalur
integration test menjalankan alur catatan lokal saja, tanpa membuka tab Posts
atau memanggil API. Jalankan `flutter test` untuk unit/widget test dan
`flutter test integration_test/app_test.dart` pada perangkat/emulator yang
mendukung plugin sqflite untuk skenario end-to-end.

## Hasil Pengujian & Analisis Statis

| Perintah Pengujian | Target | Hasil |
| :--- | :--- | :--- |
| `flutter test --coverage` | Unit & Widget Test (`test/`) | **+19: All tests passed!** (Coverage report generated di `coverage/lcov.info`) |
| `flutter test integration_test/app_test.dart -d WKOJKJ6XCQR46LIV` | End-to-End Integration Test (Android 13 / RMX3085) | **+1: All tests passed!** (01m 35s) |
| `flutter analyze` | Static Analysis | **No issues found!** |

### Temuan yang Belum Terselesaikan
- Pengujian integrasi saat ini difokuskan pada alur utama catatan lokal (`sqflite`) agar deterministik dan bebas ketergantungan jaringan eksternal; pengujian integrasi lintas tab **Posts** dan *streaming* **Asisten AI** masih menggunakan *widget/unit test* dengan *fake service* agar tidak terpengaruh kuota API atau perubahan data server publik.

---

## Refleksi

1. **Bug apa yang paling mungkin terlewat tanpa pengujian yang Anda tulis?**
   - Kegagalan repository yang secara diam-diam tertelan dan ditampilkan sebagai *empty list* (`Belum ada catatan`), alih-alih menampilkan pesan *error* dan tombol **Coba lagi** kepada pengguna.
   - Input judul catatan yang hanya berisi spasi (`"   "`) lolos validasi atau tersimpan tanpa normalisasi `trim()`, serta inkonsistensi pencarian judul yang sensitif terhadap huruf kapital (*case-sensitive*).
2. **Bagian mana yang perlu fake, dan bagaimana fake itu membuat pengujian lebih konsisten?**
   - Layer sumber data eksternal dan dependensi I/O seperti `NoteRepository` (database lokal `sqflite`) serta `AiService` (permintaan jaringan/streaming HTTP ke Gemini API) perlu diganti menggunakan *fake*.
   - Dengan *fake*, pengujian dapat mengontrol kondisi sukses, daftar kosong, maupun simulasi *exception/failure* secara instan dan deterministik tanpa bergantung pada koneksi internet, kuota API, maupun sisa data dari sesi pengujian sebelumnya.
3. **Apa perbedaan nilai yang diberikan pengujian widget dan pengujian integrasi pada fitur Anda?**
   - **Pengujian widget** memeriksa perilaku komponen UI tertentu secara terisolasi (seperti validasi form dialog editor, tampilan *empty state*, dan pesan *error* pada `NotesPage`) dengan waktu eksekusi sangat cepat (~11 detik untuk 19 test) tanpa perlu membangun APK.
   - **Pengujian integrasi** (`integration_test/app_test.dart`) memverifikasi bahwa seluruh lapisan aplikasi—mulai dari inisialisasi `GoRouter`, penyimpanan nyata di `sqflite`, pembaruan *state* Riverpod, hingga pemfilteran daftar di layar perangkat fisik Android (`RMX3085`)—bekerja selaras dari awal hingga akhir (*end-to-end*).