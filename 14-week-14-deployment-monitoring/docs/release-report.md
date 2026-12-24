# Release Report — Beta Candidate v1.2.0+3 (`week5_offline_notes`)

## 1. Identitas Kandidat Rilis
- **Nama Aplikasi:** Week 5 Offline Notes (`week5_offline_notes`)
- **Versi & Build Number:** `1.2.0+3` (Semantic Versioning: penambahan fitur *telemetry* Crashlytics & Analytics pasca-rilis)
- **Commit Kandidat Rilis:** `<isi-hash-commit-terbaru>` (lulus pemeriksaan `flutter analyze` dan 19 unit/widget test)
- **Artefak Rilis:** `app-release.aab` & `app-release.apk`
- **Project Firebase:** `week5-offline-notes-beta`

---

## 2. Bukti Distribusi & Pengujian Perangkat
Karena akun Google Play Console tidak tersedia untuk distribusi publik/internal berbayar, distribusi beta terbatas dilakukan melalui jalur alternatif resmi **Firebase App Distribution** (DevOps & Engagement):

- **Metode Distribusi:** Firebase App Distribution (Private Beta Track)
- **Tester Terdaftar:** Pengujian internal terbatas (1 akun pengembang/tester terverifikasi)
- **Perangkat Uji:** Realme 8 (`RMX3085`), Android 13
- **Bukti Screenshot:** Tersimpan di folder `screenshots/` (menampilkan status unggahan rilis pada Firebase App Distribution, tampilan aplikasi terpasang di perangkat uji, serta dasbor Crashlytics & Analytics).

### Hasil Verifikasi Alur Utama di Perangkat Uji
| Skenario Uji | Langkah Reproduksi | Hasil yang Diharapkan | Hasil Aktual | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Penyimpanan Catatan Lokal (`sqflite`)** | Tambah, cari, ubah, dan hapus catatan dalam mode offline | Data tersimpan persisten di SQLite dan langsung tampil pada daftar | Berjalan normal tanpa lag atau error | **Lulus** |
| **Event Analytics Non-Sensitif** | Tambah catatan baru (`note_created`) dan tekan tombol uji event di menu Pengaturan | Event tercatat di Firebase Analytics tanpa memuat judul/isi catatan | Event muncul di dasbor Firebase Analytics | **Lulus** |
| **Pelaporan Non-Fatal Crashlytics** | Buka menu Pengaturan $\rightarrow$ tekan **Kirim Non-Fatal Error (Crashlytics)** | Stack trace terkirim ke Crashlytics dengan versi `1.2.0+3` | Laporan non-fatal tampil di dasbor Crashlytics | **Lulus** |

---

## 3. Temuan Telemetry, Dampak, dan Keputusan Rilis
- **Temuan Sinyal Telemetry:**
  - *Crash-free sessions / users:* **100%** selama sesi pengujian internal (0 *fatal crash*).
  - *Non-fatal issues:* Hanya 1 laporan uji sengaja (`Beta telemetry non-fatal test`) yang dipicu dari menu **Beta Telemetry & Diagnostics** untuk memverifikasi konektivitas SDK.
  - *Analytics events:* Event `note_created` dengan parameter kategori `{'screen_name': 'notes'}` berhasil diterima tanpa menyertakan PII (*Personally Identifiable Information*).
- **Dampak:** Alur inti catatan lokal, navigasi `GoRouter`, penyimpanan `FlutterSecureStorage`, serta pengiriman sinyal diagnostik berjalan stabil pada Android 13.
- **Keputusan Rilis:** **LANJUTKAN (GO)** untuk mempertahankan kandidat `1.2.0+3` sebagai rilis beta stabil, dengan catatan tombol diagnostik manual pada halaman Pengaturan akan disembunyikan di balik flag mode *debug/beta* sebelum rilis produksi penuh.
- **Langkah Berikutnya:**
  1. Menambahkan *upload keystore* produksi yang disimpan di **GitHub Actions Secrets** untuk menandatangani AAB secara otomatis pada pipeline CD.
  2. Menyembunyikan panel **Beta Telemetry & Diagnostics** pada *build* produksi (`kReleaseMode`) agar pengguna akhir hanya mengirim telemetri otomatis.

---

## 4. Catatan Penggunaan AI & Verifikasi Log
Selama proses konfigurasi rilis dan analisis log, asisten AI digunakan dengan batasan keamanan ketat:
- **Konteks Log yang Disamarkan:** Sebelum membagikan output terminal atau konfigurasi ke AI, nilai sensitif seperti `apiKey` pada `firebase_options.dart`, `appId`, *package identifier* spesifik, serta API Key Gemini pengguna dihapus/disamarkan menjadi `<REDACTED>`.
- **Cara Memverifikasi Saran AI:**
  1. Memeriksa setiap perubahan kode pada `lib/main.dart`, `lib/core/telemetry/telemetry_service.dart`, dan `lib/features/notes/presentation/pages/setting_page.dart` secara manual baris demi baris.
  2. Menjalankan `flutter analyze` dan seluruh 19 *unit/widget test* (`flutter test`) untuk memastikan inisialisasi Firebase tidak merusak pengujian terisolasi.
  3. Memverifikasi langsung kemunculan *event* dan *stack trace* pada dasbor resmi **Firebase Console** setelah menjalankan APK di perangkat fisik `RMX3085`.