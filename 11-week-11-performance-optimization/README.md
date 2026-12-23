# Week 11 — Performance Optimization

## Ringkasan

Praktikum ini menerapkan dan mendokumentasikan optimasi performa pada aplikasi
Flutter `week5_offline_notes`: isolasi paint daftar catatan, rebuild tema yang
lebih granular, penggunaan widget statis `const` dan daftar lazy, serta cache
GET in-memory dengan Dio. Folder [`lib/`](lib/) berisi salinan terbaru dari
`Praktikum/week5_offline_notes/lib/`.

## Perbandingan Profiling

| Metrik | Before | After |
|---|---:|---:|
| Average FPS | 60 FPS | 60 FPS |
| UI frame time rata-rata | ~2.4 ms (puncak ~5.5 ms) | ~1.0 ms |
| Raster frame time rata-rata | ~5.2 ms (puncak ~7.0 ms) | ~3.6 ms |
| Jank frames | 6 | 2 |
| Heap memory | ~46.8 MB | ~43.2 MB |

Profil before: [`screenshots/before-profile.png`](screenshots/before-profile.png).
Profil after: [`screenshots/after-profile.png`](screenshots/after-profile.png).
Rincian pengukuran dan perubahan kode: [`docs/performance-report.md`](docs/performance-report.md).

## Bukti Mesin Hijau

- `flutter analyze` — `No issues found!`
- `flutter test` — `+10: All tests passed!`

Bukti keluaran perintah: [`screenshots/test-analyze.png`](screenshots/test-analyze.png).

## Refleksi

1. **Optimasi mana yang berdampak terbesar?**
   Untuk perpindahan antar-tab Posts, cache GET Dio paling langsung menghindari
   request dan parsing berulang selama TTL 60 detik. Untuk interaksi input,
   `RepaintBoundary` membatasi area paint; `.select` mencegah perubahan status
   async yang tidak mengubah boolean tema memicu rebuild root. Dampaknya berbeda
   sesuai jalur kerja, jadi tidak tepat menyimpulkan satu optimasi menjelaskan
   seluruh perubahan metrik.

2. **Bagaimana memastikan hasilnya bukan placebo?**
   Bandingkan skenario interaksi yang sama di Flutter DevTools dalam profile
   mode dan gunakan metrik frame/jank sebelum-sesudah, seperti bukti yang
   ditautkan di atas. Selain itu, test interceptor menguji hit cache GET,
   kedaluwarsa TTL, serta bypass POST dan streaming; `flutter analyze` dan
   `flutter test` memvalidasi kualitas kode dan perilaku.

3. **Apa trade-off kompleksitas dan performa?**
   Cache menambah state dan kebijakan TTL, memakai memori terbatas, dan perlu
   membedakan request GET biasa dari POST/streaming. `.select` dan
   `RepaintBoundary` menambah aturan optimasi yang perlu dipahami saat merawat
   widget tree. Batas 100 entri dan TTL 60 detik membatasi penggunaan memori dan
   umur respons yang disimpan.

4. **Kapan sebaiknya menghindari premature optimization?**
   Hindari optimasi sebelum ada bottleneck terukur atau saat fitur/perilaku
   belum stabil. Ukur dulu pada profile mode dengan skenario representatif;
   jika frame time masih nyaman di dalam anggaran 16.67 ms untuk 60 FPS dan
   tidak ada gejala nyata, kompleksitas tambahan belum tentu bermanfaat.
