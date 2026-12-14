# Week 10: Integrasi Fitur AI (`week5_offline_notes`)

## Deskripsi Fitur
Menambahkan **Asisten Catatan AI** (*Chat Interface* dengan *real-time streaming response*) ke aplikasi `week5_offline_notes` menggunakan Google Gemini API (`gemini-3.8-flash`), Riverpod, `Dio`, dan `flutter_secure_storage`.

## Tabel Risiko dan Mitigasi (Privasi & Biaya)

| Risiko | Mitigasi yang Diterapkan |
| :--- | :--- |
| **Kebocoran API Key di Repositori** | Kunci API tidak pernah ditulis di kode sumber; disimpan secara lokal menggunakan `flutter_secure_storage` melalui dialog pengaturan di aplikasi. |
| **Kebocoran Data Pribadi Pengguna** | Tidak mengirimkan isi database catatan lokal secara otomatis ke cloud; hanya prompt yang diketik langsung oleh pengguna yang dikirim ke API. |
| **Biaya & Kuota Request Melonjak** | Membatasi panjang respons via *system prompt* (maksimal 3 paragraf), mencegah pengiriman ganda saat *streaming* berlangsung, serta menggunakan model ringan (`gemini-2.5-flash`). |
| **API Error / Koneksi Offline** | Menangani `DioException` dan *timeout* dengan menampilkan dialog *fallback* ramah (`Layanan AI Sibuk`) sehingga fitur catatan offline tetap berjalan normal. |

## Bukti Mesin Hijau (`analyze` & `test`)
- `flutter analyze`: `No issues found!`
- `flutter test --reporter expanded`: `All tests passed!` (8/8 test lulus, termasuk widget test *streaming response* dan *fallback* error pada `test/ai_chat_page_test.dart`).
- Log lengkap *system prompt*, *user prompt*, dan refleksi tersedia di [`docs/ai-log.md`](docs/ai-log.md), serta tangkapan layar pengujian tersimpan di [`screenshots/`](screenshots/).