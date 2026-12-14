# Week 9: AI-Assisted Development (`week5_offline_notes`)

## Fitur yang Ditambahkan
- **Pencarian Judul Catatan (*Real-time Search*)**: Memfilter daftar catatan berdasarkan judul secara *case-insensitive* melalui `SearchNotes` use case dan Riverpod `filteredNotesProvider`.
- **Empty State Pencarian**: Menampilkan pesan `"Tidak ada catatan yang cocok"` saat kata kunci tidak ditemukan, dan `"Belum ada catatan"` saat daftar catatan memang kosong.

## Ringkasan Prompt Inti
Menggunakan Formula 5 Slot (Peran, Konteks arsitektur & kontrak `NoteRepository`, Tugas fitur search + empty state, Batas isolasi layer `domain/` & maksimal 80 baris, Output kode + 3 test case). Detail lengkap dan log audit tersimpan di [`docs/ai-log.md`](docs/ai-log.md).
