# Laporan Optimasi Performa — Week 11

## Identitas

- **Nama:** Gaduh Prakoso
- **NIM:** 244107020150
- **Proyek:** `week5_offline_notes`
- **Target profiling:** 60 FPS (anggaran sekitar 16.67 ms per frame)

## Baseline Metrics

Pengukuran before yang disediakan untuk praktikum:

| Metrik | Baseline |
|---|---:|
| Average FPS | 60 FPS |
| UI frame time rata-rata | ~2.4 ms |
| UI frame time puncak | ~5.5 ms |
| Raster frame time rata-rata | ~5.2 ms |
| Raster frame time puncak | ~7.0 ms |
| Jank frames | 6 |
| Heap memory | ~46.8 MB |

Temuan baseline dirujuk pada
[`screenshots/before-profile.png`](../screenshots/before-profile.png). Interaksi
search dan animasi input dapat bersaing untuk paint, pengamatan state tema
secara keseluruhan dapat membangun ulang `MyApp` saat status `AsyncValue`
berubah, sementara request GET Posts yang berulang dapat mengulang kerja
jaringan dan decode.

## Optimasi pada Kode

Salinan kode yang dirujuk berada di folder [`lib/`](../lib/). Nomor baris di
bawah merujuk ke salinan tersebut. Catatan akurasi: `RepaintBoundary`,
konstruktor `const` yang disebut, dan `ListView.builder` sudah ada di sumber
`week5_offline_notes` sebelum perubahan sebelumnya; elemen itu dipertahankan,
bukan diubah ulang. `.select` dan klien Dio bersama/cache adalah implementasi
yang ditambahkan pada perubahan tersebut.

1. **Isolasi paint — `RepaintBoundary`**
   [`notes_page.dart:94`](../lib/features/notes/presentation/pages/notes_page.dart#L94)
   membungkus `_NotesBody` di dalam `RepaintBoundary`. Ini memisahkan layer
   paint daftar dari perubahan visual search bar. Ketika query berubah, daftar
   tetap perlu dibangun dan digambar ulang untuk menampilkan hasil yang benar;
   boundary bukan mekanisme untuk mencegah rebuild itu.

2. **Rebuild state granular — Riverpod `.select`**
   [`main.dart:72`](../lib/main.dart#L72) memilih
   `asyncVal.value ?? false` dari `darkModeProvider`. `MyApp` bereaksi terhadap
   perubahan boolean tema, bukan sekadar perubahan status loading/error dengan
   nilai boolean yang sama.

3. **Widget statis dan daftar lazy — `const`**
   [`note_tile.dart:6`](../lib/features/notes/presentation/widgets/note_tile.dart#L6)
   menyediakan konstruktor `const` untuk `NoteTile`, dan
   [`note_tile.dart:21`](../lib/features/notes/presentation/widgets/note_tile.dart#L21)
   memakai `const Chip` untuk label statis.
   [`posts_page.dart:68`](../lib/features/notes/presentation/pages/posts_page.dart#L68)
   memakai `const Divider`; daftar Posts memakai `ListView.builder` di
   [`posts_page.dart:88`](../lib/features/notes/presentation/pages/posts_page.dart#L88).
   Konstruktor `const` menghindari pembuatan ulang instance widget statis yang
   identik, sementara builder membangun item sesuai kebutuhan scroll.

4. **Dio in-memory cache interceptor**
   [`providers.dart:3`](../lib/core/providers.dart#L3) membuat klien Dio bersama
   dan memasang `InMemoryCacheInterceptor` (deklarasi di
   [`providers.dart:5`](../lib/core/providers.dart#L5)). Cache memakai strategi
   cache-first dengan TTL 60 detik untuk respons GET sukses non-stream, kunci
   berdasarkan URI dan header relevan, dan kapasitas maksimum 100 entri.
   [`sync.dart:67`](../lib/features/notes/data/sync.dart#L67) memakai klien itu
   untuk GET Posts. POST serta `ResponseType.stream` dilewati; Asisten AI tetap
   memakai POST streaming SSE dan tidak ter-cache.

## Metrik After Optimization

Hasil after yang disediakan untuk skenario profiling yang sama:

| Metrik | Before | After |
|---|---:|---:|
| Average FPS | 60 FPS | 60 FPS |
| UI frame time rata-rata | ~2.4 ms | ~1.0 ms |
| Raster frame time rata-rata | ~5.2 ms | ~3.6 ms |
| Jank frames | 6 | 2 |
| Heap memory | ~46.8 MB | ~43.2 MB |

Bukti after dirujuk pada
[`screenshots/after-profile.png`](../screenshots/after-profile.png). Angka
profiling di laporan ini adalah metrik praktikum yang diberikan; tidak
ditambahkan pengukuran numerik lain.
