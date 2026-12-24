# Week 14: Deployment dan Monitoring (`week5_offline_notes`)

## Ringkasan Rilis Beta (`1.2.0+3`)
Pada tahap ini, proyek `week5_offline_notes` disiapkan sebagai kandidat rilis beta (`1.2.0+3`) yang dilengkapi pemantauan stabilitas dan penggunaan fitur pasca-rilis menggunakan **Firebase Crashlytics**, **Firebase Analytics**, serta distribusi internal melalui **Firebase App Distribution**.

- **Laporan Rilis Lengkap:** Lihat [`docs/release-report.md`](docs/release-report.md)
- **Bukti Dashboard & Perangkat:** Lihat folder [`screenshots/`](screenshots/)

### Konfigurasi Telemetry yang Diterapkan
1. **Global Crash Handler (`lib/main.dart`):** Menangkap *fatal error* framework Flutter (`FlutterError.onError`) dan error asinkron platform (`PlatformDispatcher.instance.onError`) ke Firebase Crashlytics.
2. **Telemetry Service (`lib/core/telemetry/telemetry_service.dart`):** Mencatat event non-sensitif (`note_created` dengan parameter `screen_name`) dan menyediakan simulasi *non-fatal error* terisolasi yang aman terhadap *widget test*.

---

## Refleksi

1. **Bukti apa yang diperlukan sebelum memperluas distribusi beta?**
   - Hasil lulus penuh pada analisis statis (`flutter analyze`) dan seluruh rangkaian pengujian otomatis (`flutter test`).
   - Tingkat *crash-free users/sessions* yang tinggi (minimal >99%) tanpa *fatal crash* pada alur utama aplikasi (`sqflite` CRUD dan navigasi).
   - Verifikasi nyata dari perangkat uji fisik bahwa *event* Analytics dan laporan *stack trace* Crashlytics masuk dengan nomor versi yang sesuai dan bebas dari kebocoran data pribadi.
2. **Bagaimana Anda memutuskan untuk menahan atau melanjutkan rilis?**
   - Rilis **ditahan (hold/rollback)** apabila ditemukan *fatal crash* berulang pada alur inti, kegagalan migrasi database lokal yang menghilangkan data pengguna, atau kebocoran kredensial pada log.
   - Rilis **dilanjutkan (go)** apabila seluruh skenario pengujian pada perangkat beta berhasil, metrik stabilitas terverifikasi di dasbor monitoring, dan tidak ada isu berdampak tinggi (*blocker*) yang belum ditangani.
3. **Data apa yang tidak perlu dikirim ke layanan monitoring?**
   - Konten pribadi pengguna (judul catatan, isi catatan, maupun riwayat percakapan dengan asisten AI).
   - Kredensial dan rahasia aplikasi (API Key Gemini, token autentikasi, password, maupun *signing key*).
   - Data identitas pribadi (*PII*) seperti alamat email, nama lengkap, maupun pengenal perangkat mentah yang tidak relevan dengan pemecahan masalah teknis.