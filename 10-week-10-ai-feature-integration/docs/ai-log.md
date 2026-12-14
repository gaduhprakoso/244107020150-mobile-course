# AI Feature Integration Log — Week 10 (`week5_offline_notes`)

**Nama:** Gaduh Prakoso  
**NIM:** 244107020150  
**Proyek:** `week5_offline_notes`  
**Fitur AI:** Asisten Catatan AI (*Chat Interface* dengan *Streaming Response*)

---

## 1. System Prompt & User Prompt

- **System Prompt:**
  "Kamu asisten catatan pribadi yang ringkas, membantu merangkum atau mengembangkan ide catatan dalam Bahasa Indonesia maksimal 3 paragraf."
- **Contoh User Prompt yang Diuji:**
  "Bantu buatkan 3 poin ide catatan belajar pemrograman mobile minggu ini."
- **Parameter & Keamanan:**
  - Model: `gemini-2.5-flash` (`streamGenerateContent?alt=sse`)
  - Penyimpanan API Key: `FlutterSecureStorage` (`key: 'gemini_api_key'`), tidak disimpan di *source code* maupun Git.

---

## 2. Output Awal AI & Implementasi

1. **`lib/core/ai_service.dart`**: Layanan komunikasi ke Gemini API menggunakan `Dio` (`ResponseType.stream`) untuk parsing SSE (*Server-Sent Events*) secara bertahap dan membaca API key dari `FlutterSecureStorage`.
2. **`lib/features/notes/presentation/pages/ai_chat_page.dart`**: Antarmuka chat berbasis `ConsumerStatefulWidget` dengan `LinearProgressIndicator` saat *streaming*, dialog konfigurasi API Key terenkripsi, dan `AlertDialog` *fallback* (`Layanan AI Sibuk`) saat terjadi error/offline.
3. **`lib/main.dart` & `notes_page.dart`**: Penambahan rute `/ai-chat` pada `GoRouter` dan tombol aksi ikon `Icons.auto_awesome` di halaman utama catatan.
4. **`test/ai_chat_page_test.dart`**: Widget test menggunakan `_FakeAiService` untuk memverifikasi *streaming response* dan munculnya dialog *fallback* saat error tanpa memanggil API asli.

---

## 3. Refleksi

1. **Fitur AI yang Diintegrasikan & Alasannya:** Fitur *Chat Interface* (Asisten Catatan AI) dengan *streaming response*, karena paling relevan untuk membantu pengguna merangkum maupun mengembangkan ide catatan di aplikasi `week5_offline_notes` tanpa membutuhkan izin perangkat keras tambahan.
2. **Cara Melindungi Privasi Pengguna:** API Key disimpan terenkripsi menggunakan `flutter_secure_storage` (bukan *hardcoded* di kode sumber), serta aplikasi tidak mengirimkan isi seluruh database catatan lokal atau data sensitif secara otomatis ke API tanpa input eksplisit dari pengguna.
3. **Fallback Saat Layanan AI Error:** Menggunakan blok `try-catch` pada stream `DioException` untuk menangkap kegagalan jaringan, kuota habis, atau API key kosong, lalu menampilkan `AlertDialog` ramah (`Layanan AI Sibuk`) agar pengguna tetap dapat memakai fitur catatan offline tanpa *crash*.
4. **Satu Hal yang Dipelajari tentang UX Fitur AI di Mobile:** Penggunaan *streaming response* beserta indikator *loading* (`LinearProgressIndicator`) membuat aplikasi terasa jauh lebih responsif dibandingkan menunggu seluruh jawaban selesai diunduh sekaligus.