## week 8 Mid Project Review & Code Review

## Tujuan pembelajaran
- menjelaskan Git Flow dan strategi branching (main, develop, feature/*, fix/*);
- menulis commit dan Pull Request yang berkualitas dan mudah direview;
- melakukan peer code review yang konstruktif dengan checklist terstruktur;
- menjalankan static analysis dan formatter (flutter analyze, dart format) hingga bersih;
- menilai kesiapan project tengah semester dan menindaklanjuti hasil review;
- memverifikasi saran review dari AI sebelum diterapkan.

## Praktikum 1: Hygiene branch dan commit

### 1. Audit riwayat Anda
```
git log --oneline -15
git branch -a
git status
```

### 2. Buat branch kerja yang benar
```
git checkout develop
git pull origin develop
git checkout -b feat/notes-validation
# kerjakan satu perubahan kecil ...
git add -p
git commit -m "feat(notes): validasi judul kosong + test"
git push -u origin feat/notes-validation
```


## Praktikum 2: PR dan peer review

### 1. Buka PR kecil
```
Judul: feat(notes): validasi judul kosong + test
Masalah: pengguna bisa menyimpan catatan tanpa judul.
Solusi: validasi di use case + pesan error di UI.
Cara uji: 1) tambah catatan kosong -> error muncul.
  2) flutter test test/validate_note_test.dart
Closes #12
```

### 2. Komentar yang baik
```
Kurang: "kode ini jelek, perbaiki"
Baik: "Fungsi build 60 baris + 3 tanggung jawab.
  Usul: pecah validasi ke core/validate.dart.
  Alasan: bisa diunit-test tanpa widget."
```

### 3. Tindak lanjut dan merge

## Praktikum 3: Static analysis dan mid review

### 1. Bersihkan dengan mesin
```
flutter analyze
dart format --set-exit-if-changed .
flutter test
```

### 2. Aktifkan penolakan otomatis (CI)
```
name: ci
on: [pull_request]
jobs:
  verify:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: flutter analyze
      - run: flutter test
```

## AI Challenge

### AI Prompt Challenge
```
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

