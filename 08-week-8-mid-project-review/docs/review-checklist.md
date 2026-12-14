# Review Checklist & Simulasi Perbaikan Pesan Commit

| No | Pesan Commit Lama (Sebelum) | Pesan Commit Konvensional (Sesudah) | Alasan Perbaikan |
| :--- | :--- | :--- | :--- |
| 1 | `push repo week 7 to week 8` | `chore(week8): migrasi struktur baseline flutter dari week 7` | Menjelaskan tipe perubahan (`chore`), cakupan (`week8`), dan konteks migrasi project, bukan sekadar aksi push. |
| 2 | `fix bug` | `fix(ui): cegah render overflow pada tampilan utama + widget test` | Menjelaskan komponen yang diperbaiki (`ui`), masalah spesifiknya, serta bukti pengujian (`+ widget test`). |
| 3 | `update` | `feat(notes): validasi judul kosong sebelum simpan + unit test` | Menjelaskan fitur baru (`feat`), modul yang disentuh (`notes`), dan bukti verifikasi (`+ unit test`). |