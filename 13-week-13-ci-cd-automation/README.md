# Week 13: CI/CD dan Otomatisasi (`week5_offline_notes`)

## Ringkasan Pipeline
Pipeline otomatis dikonfigurasi menggunakan **GitHub Actions** pada `.github/workflows/flutter-ci.yml` yang berjalan pada setiap `push` maupun `pull_request` ke branch `main` (serta pemicu manual `workflow_dispatch`).

### Tahapan Pemeriksaan & Build
1. **Format Check:** `dart format --output=none --set-exit-if-changed .`
2. **Static Analysis:** `flutter analyze --fatal-infos`
3. **Automated Testing:** `flutter test --coverage` (19 unit & widget tests)
4. **Release Build:** `flutter build apk --release` dan `flutter build appbundle --release`
5. **Artifact Upload:** Mengunggah `app-release.apk` dan `app-release.aab` ke artefak GitHub Actions (`android-builds-v1.1.0`, retensi 7 hari).

## Bukti Eksekusi Pipeline & Artefak
- **Workflow File:** `.github/workflows/flutter-ci.yml`
- **Versi Rilis Saat Ini:** `1.1.0+2` (tag `v1.1.0`)
- **Rencana Versi Berikutnya:** `1.2.0+3` — penambahan sinkronisasi catatan multi-perangkat dan otomatisasi *release signing* pada workflow rilis terpisah.
- **Bukti Screenshot:** Tersimpan di folder `screenshots/` (menampilkan seluruh step hijau dan artefak `android-builds-v1.1.0` siap unduh).

## Risiko Keamanan yang Masih Perlu Ditangani
- **Release Signing Keystore:** Saat ini `flutter build apk --release` dan `appbundle --release` masih menggunakan konfigurasi *debug signing* bawaan Gradle untuk kebutuhan verifikasi artefak internal. Untuk distribusi publik ke Google Play Store, diperlukan *upload keystore* produksi yang disimpan terenkripsi di **GitHub Actions Secrets** (`KEYSTORE_BASE64`, `KEY_ALIAS`, `KEY_PASSWORD`, `STORE_PASSWORD`) dan hanya dieksekusi pada workflow rilis bertag (bukan pada *pull request* publik).
- **Kredensial API AI:** API Key Gemini tetap tidak pernah ditanam melalui `--dart-define` (karena nilai `--dart-define` ikut terkompilasi ke dalam biner APK/AAB dan dapat diekstrak), melainkan dimasukkan pengguna secara lokal ke `FlutterSecureStorage`.

## Refleksi

1. **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
   Ketidaksesuaian format penulisan kode Dart (`dart format`), peringatan analisis statis (`flutter analyze --fatal-infos`), serta regresi logika atau UI pada 19 *unit/widget test* terdeteksi secara otomatis sebelum kode digabungkan ke branch `main`.
2. **Informasi apa yang Anda dibutuhkan untuk menyelidiki build yang gagal?**
   Log detail per langkah (*step log*) pada halaman run **GitHub Actions** (seperti baris file yang gagal `dart format`, pesan *error* kompilasi Gradle/Dart, atau stack trace *assertion* `flutter test` yang gagal), hash *commit* pemicu, serta versi Flutter SDK/runner yang digunakan.
3. **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?**
   Peninjauan kode (*Pull Request code review*), verifikasi izin aplikasi (*permissions*) dan konfigurasi *release signing keystore*, serta pengujian manual pada perangkat fisik Android (khususnya alur database `sqflite` dan komunikasi jaringan/API key asli) sebelum artefak AAB diunggah ke Google Play Console.