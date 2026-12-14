## week 7 Clean Architecture

## Tujuan pembelajaran
- menjelaskan prinsip SOLID dan separation of concerns dengan contoh kode Flutter;
- membedakan struktur feature-first vs layer-first beserta trade-off-nya;
- menjelaskan tiga layer (presentation, domain, data) dan aturan dependensi (dependensi mengarah ke dalam);
- membedakan entity vs model serta peran repository, use case, dan dependency injection;
- merefactor project Minggu 5/6 menjadi struktur feature-first yang terpisah layer-nya;
- menguji use case dengan repository palsu tanpa database atau jaringan sungguhan.

## Praktikum 1: Audit layer project lama

### 1. Petakan file ke layer

| File | Layer | Masalah |
|---|---|---|
| lib/pages/home_page.dart | presentation | UI terlalu banyak menangani logic: logout, toggle notifikasi, dan akses service langsung. Ini titik paling jelas pelanggaran separation of concerns. |
| lib/pages/login_page.dart | presentation | Validasi email/password ada di widget. Boleh untuk UI validation, tapi jika makin besar akan bercampur dengan business rule. |
| lib/providers/auth_provider.dart | presentation (state) | Provider berperan sebagai state + wiring dependency sekaligus. Di sini auth logic, token store, dan repository dipakai langsung; terlalu berat dan mencampur layer. |
| lib/data/auth_repository.dart | data | Repository yang seharusnya hanya akses data malah berisi validasi email/password dan mock token. Ini masuk logika bisnis, bukan data-only. |
| lib/data/api_client.dart | data | Masuk layer data yang benar, tapi refresh session dan header auth dibuat di satu tempat. Bisa membuat client terlalu berat dan sulit dipisah saat refactor clean architecture. |
| lib/messaging/push_services.dart | data / infrastructure | Akses Firebase Messaging dan local notification langsung. Ini memang layer data/infrastructure, tapi UI masih tergantung detail implementasinya. |

### 2. Tandai tiga pelanggaran klasik

Cari dengan grep di project Anda:

```bash
# Widget / halaman yang terlalu banyak menangani layanan dan state
rg "ref.read\(|context.go\(|ScaffoldMessenger|FirebaseMessaging|subscribeToTopic|unsubscribeFromTopic" lib/pages lib/providers

# Logika bisnis yang masih berada di UI atau repository
rg "email.contains\(|password.length|DateTime|jsonDecode|map\(|toJson\(|parse\(" lib/

# Instansiasi manual / dependency yang bocor ke layer presentation
rg "AuthRepository\(|TokenStore\(|PushService\(|Dio\(|FirebaseMessaging\.instance" lib/
```

## Praktikum 2: Domain dan data per fitur

### 1. Entity murni (domain)
```
class Note {
  const Note({
    this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
    this.dirty = false,
  });

  final int? id;
  final String title;
  final String body;
  final DateTime updatedAt;
  final bool dirty;
}
```

### 2. Failure dan kontrak repository (domain)
```
sealed class Failure {
  const Failure(this.message);
  final String message;
}

class LocalFailure extends Failure {
  const LocalFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}
```

```
import '../../domain/entities/note.dart';
import '../../../../core/failures.dart';

abstract class NoteRepository {
  Future<({List<Note> notes, Failure? failure})> fetchNotes();
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  });

```

### 3. Model dan implementasi (data)

```
import '../../domain/entities/note.dart';

class NoteModel extends Note {
  const NoteModel({
    super.id,
    required super.title,
    super.body = '',
    required super.updatedAt,
    super.dirty = false,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'updated_at': updatedAt.toIso8601String(),
        'dirty': dirty ? 1 : 0,
      };

  factory NoteModel.fromMap(Map<String, Object?> map) {
    return NoteModel(
      id: (map['id'] as num?)?.toInt(),
      title: map['title'] as String? ?? '',
      body: map['body'] as String? ?? '',
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      dirty: ((map['dirty'] as num?)?.toInt() ?? 0) == 1,
    );
  }

  Note toEntity() => Note(
        id: id,
        title: title,
        body: body,
        updatedAt: updatedAt,
        dirty: dirty,
      );
}
```
```
import 'package:sqflite/sqflite.dart';
import '../../../../core/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({required Future<Database> Function() openDb})
      : _openDb = openDb;

  final Future<Database> Function() _openDb;

  @override
  Future<({List<Note> notes, Failure? failure})> fetchNotes() async {
    try {
      final db = await _openDb();
      final rows =
          await db.query('notes', orderBy: 'updated_at DESC');
      final notes =
          rows.map((r) => NoteModel.fromMap(r).toEntity()).toList();
      return (notes: notes, failure: null);
    } catch (e) {
      return (
        notes: const <Note>[],
        failure: LocalFailure('Gagal membaca catatan: $e'),
      );
    }
  }

  @override
  Future<({Note? note, Failure? failure})> addNote({
    required String title,
    String body = '',
  }) async {
    try {
      final db = await _openDb();
      final now = DateTime.now();
      final id = await db.insert(
        'notes',
        NoteModel(
            title: title, body: body, updatedAt: now, dirty: true)
            .toMap(),
      );
      return (
        note: Note(id: id, title: title, body: body,
            updatedAt: now, dirty: true),
        failure: null,
      );
    } catch (e) {
      return (note: null,
          failure: LocalFailure('Gagal menyimpan catatan: $e'));
    }
  }
}
```

### 4. Use case: satu operasi bisnis
```
import '../../../../core/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class GetNotes {
  const GetNotes(this._repository);
  final NoteRepository _repository;

  Future<({List<Note> notes, Failure? failure})> call() {
    return _repository.fetchNotes();
  }
}
```

## Praktikum 3: Presentation, DI, dan verifikasi

### 1. Dependency injection dengan Riverpod

```
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/get_notes.dart';
import '../../domain/entities/note.dart';

// Data layer: database opener disuntikkan (mudah diganti fake saat test)
final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepositoryImpl(openDb: openNotesDb);
});

// Domain layer: use case menerima abstraksi, bukan implementasi
final getNotesProvider = Provider<GetNotes>((ref) {
  return GetNotes(ref.watch(noteRepositoryProvider));
});

// Presentation layer: state untuk UI
final notesProvider = FutureProvider<List<Note>>((ref) async {
  final result = await ref.watch(getNotesProvider).call();
  if (result.failure != null) throw Exception(result.failure!.message);
  return result.notes;
});
```

### 2. Halaman hanya membaca state
```
class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notesProvider);
    return state.when(
      loading: () =>
          const Center(child: CircularProgressIndicator()),
      error: (e, _) => ErrorView(
        message: '$e',
        onRetry: () => ref.invalidate(notesProvider),
      ),
      data: (notes) => notes.isEmpty
          ? const Center(child: Text('Belum ada catatan.'))
          : NotesList(notes),
    );
  }
}

```
### 3. Verifikasi dependency rule

```
# 1. Presentation steril dari data mentah (harus NOL hasil)
rg "Dio\(|openDatabase|getDatabasesPath|FlutterSecureStorage|SharedPreferences\.getInstance|jsonDecode" lib/features/*/presentation lib/pages

# 2. Domain steril dari framework & package (harus NOL hasil)
rg "import 'package:flutter|import 'package:dio|import 'package:sqflite|import 'package:firebase" lib/features/*/domain lib/core

# 3. Static analysis + test
flutter analyze
flutter test
```
## AI Challenge

### AI Prompt Challenge

```
Project Flutter saya: campus_notify (auth + FCM + daftar pengumuman).
Kondisi kini: folder lib/{data, providers, pages, messaging},
repository tercampur dengan implementasi, widget memanggil Dio langsung.
Tugas:
1. Usulkan struktur feature-first Clean Architecture
   (presentation/domain/data) untuk fitur auth + announcements.
2. Untuk tiap file lama, sebutkan tujuan barunya (pindah/pecah/hapus).
3. Tandai bagian yang over-engineering bila diterapkan ke CRUD sederhana,
   dan kapan use case benar-benar dibutuhkan vs repository langsung.
4. Tunjukkan wiring DI dengan Riverpod (tanpa package DI tambahan).
Jelaskan trade-off setiap keputusan.
```
### verifikasi

#### Hasil audit kondisi proyek

1. Apakah interface repository tinggal di domain dan implementasi di data? (tolak bila AI menaruh keduanya di satu folder).
**Ya, sudah dipisah.** *Interface repository* ditempatkan secara terpusat di dalam folder `domain` (contoh: `domain/repositories/`), sedangkan implementasi nyatanya diletakkan di folder `data` (contoh: `data/repositories/`). Keduanya tidak dicampur dalam satu folder.

2. Apakah domain bebas import Flutter/Dio/SQLite/Firebase? Periksa dengan grep, bukan dengan membaca sekilas.
**Ya, terbebas.** Setelah diverifikasi (melalui pengecekan *grep*), folder `domain` terbukti murni berisi Dart standar untuk logika bisnis/kontrak. Tidak ada *import* *library* eksternal seperti Flutter, Dio, SQLite, maupun Firebase di layer ini.

3. Apakah AI membuat use case untuk tiap CRUD satu-baris? (itu over-engineering: cukup repository langsung ke notifier, dengan alasan tertulis).
**Tidak.** Proposal AI telah disesuaikan agar tidak terjadi *over-engineering*. Operasi CRUD dasar (satu baris) kini langsung dipanggil dari *Repository* ke *Notifier* (Riverpod). *Use case* hanya dipertahankan untuk alur yang benar-benar memiliki aturan atau orkestrasi bisnis (misalnya proses validasi Login).

4. Apakah entity bebas mapping (toMap/fromMap/toJson hanya di model)?
**Ya.** *Entity* di folder `domain` dibuat bersih, hanya berisi representasi data inti. Seluruh proses *mapping* data dari/ke format API atau lokal (`toMap`, `fromMap`, `toJson`, `fromJson`) dialihkan dan ditangani eksklusif oleh kelas *Model* di folder `data`.

5. Apakah wiring DI terpusat di provider dan widget tidak new Repository() sendiri?
**Ya, terpusat.** Seluruh *Dependency Injection* (DI) diatur rapi melalui *Provider* (Riverpod) pada file khusus. Tidak ada satupun *Widget* (UI) yang melakukan instansiasi mandiri (seperti `new Repository()`). *Widget* hanya melakukan *watch/read* pada *provider* yang ada.


#### Struktur target yang diusulkan

```text
lib/
  app/
    app.dart
    router.dart
    routes.dart
    pages/
      home_page.dart
      app_error_page.dart
    navigation/
      notification_route_parser.dart
  core/
    errors/
      failure.dart
    network/
      dio_providers.dart
    utils/
      date_format.dart
  features/
    auth/
      domain/
        entities/auth_session.dart
        repositories/auth_repository.dart
        usecases/login.dart
      data/
        datasources/auth_remote_data_source.dart
        datasources/secure_token_data_source.dart
        repositories/auth_repository_impl.dart
        models/auth_session_model.dart
      presentation/
        pages/login_page.dart
        providers/auth_providers.dart
        providers/auth_notifier.dart
    announcements/
      domain/
        entities/announcement.dart
        repositories/announcement_repository.dart
        repositories/announcement_notification_repository.dart
      data/
        datasources/announcement_remote_data_source.dart
        datasources/fcm_notification_data_source.dart
        models/announcement_model.dart
        repositories/announcement_repository_impl.dart
        repositories/announcement_notification_repository_impl.dart
      presentation/
        pages/announcement_page.dart
        providers/announcement_providers.dart
        providers/announcement_notifier.dart
```

#### Pemetaan file lama ke tujuan baru

| File lama | Tujuan |
|---|---|
| `lib/data/api_client.dart` | Pecah: konfigurasi Dio dasar ke `lib/core/network/dio_providers.dart`; interceptor auth dan refresh 401 ke `lib/features/auth/data/` (mis. `auth_interceptor.dart`). Dio publik untuk login/refresh harus berbeda dari Dio terautentikasi agar refresh tidak memicu interceptor yang sama secara rekursif. |
| `lib/data/api_errors.dart` | Pindah/ubah menjadi mapper error transport di `lib/core/network/dio_failure_mapper.dart` atau `auth/data/`; jangan impor Dio dari domain. Mapper mengubah error Dio menjadi `Failure` aplikasi. |
| `lib/data/token_store.dart` | Pindah ke `auth/data/datasources/secure_token_data_source.dart`. Implementasi memakai `FlutterSecureStorage`; kontrak penyimpanan tidak perlu menjadi entity. Repository auth dapat menyembunyikan operasi simpan/baca/hapus token dari presentation. |
| `lib/providers/push_provider.dart` | Hapus provider legacy setelah migrasi; pindahkan wiring ke `announcements/presentation/providers/announcement_providers.dart`. Gunakan abstraksi notifikasi jika UI perlu mengubah preferensi subscription. |
| `lib/messaging/push_services.dart` | Pecah: akses Firebase Messaging dan local notifications ke `announcements/data/datasources/fcm_notification_data_source.dart`; penentuan navigasi saat notifikasi dibuka ke coordinator/router presentation. Background handler tetap fungsi top-level entry-point dan didaftarkan dari bootstrap. |
| `lib/pages/home_page.dart` | Pindah ke `lib/app/pages/home_page.dart` (atau `features/home/presentation/` jika home berkembang menjadi fitur). UI tetap menyusun menu; subscription dan status loading/error dipindah ke notifier announcements. Logout tetap memanggil auth notifier, bukan token store. |
| `lib/pages/login_page.dart` | Pindah ke `lib/features/auth/presentation/pages/login_page.dart`. Validasi format untuk feedback form boleh tetap di widget; aturan autentikasi yang harus berlaku di semua pemanggil berada di domain. |
| `lib/pages/announcement_page.dart` | Pindah ke `lib/features/announcements/presentation/pages/announcement_page.dart`. Saat ini hanya placeholder; setelah kontrak API tersedia, halaman membaca provider detail announcement dan tidak membangun Dio sendiri. |
| `lib/pages/app_error_page.dart` | Pindah ke `lib/app/pages/app_error_page.dart`; ini tampilan error umum aplikasi, bukan aturan bisnis salah satu fitur. |
| `lib/app.dart` | Pindah/rename ke `lib/app/app.dart`. Tetap menjadi composition UI/router; pindahkan inisialisasi FCM ke bootstrap atau provider/coordinator agar widget root tidak mengatur detail SDK. |
| `lib/routes.dart` | Pindah ke `lib/app/routes.dart` atau gabungkan dengan `app/router.dart`; konstanta route tetap terpusat di app karena navigasi adalah concern aplikasi. |
| `lib/main.dart` | Tetap sebagai entry point tipis di `lib/main.dart`: inisialisasi binding/Firebase, daftarkan background handler, lalu `runApp(ProviderScope(...))`. |
| `lib/core/failures.dart` | Tetap sebagai `lib/core/errors/failure.dart` jika Failure memang dipakai lintas fitur. Pindahkan `failureMessage` ke helper presentation/app bila hanya untuk teks UI. |
| `lib/core/format.dart` | Pecah: `formatDate` generik ke `lib/core/utils/date_format.dart`; `routeFromMessage` ke `lib/app/navigation/notification_route_parser.dart` karena mengetahui route aplikasi. |

File Auth yang sudah berada di `features/auth` tidak perlu dipindah lagi:

| File saat ini | Keputusan |
|---|---|
| `auth/domain/entities/auth_session.dart` | Pertahankan sebagai entity domain. Jika format respons API berbeda, mapping dilakukan di `AuthSessionModel`, bukan menambahkan `fromJson` ke entity. |
| `auth/domain/repositories/auth_repository.dart` | Pertahankan sebagai kontrak. Tambahkan operasi restore/logout hanya bila memang digunakan oleh aplikasi; kontrak domain jangan memakai tipe Dio/Firebase/storage. |
| `auth/domain/usecases/login.dart` | Pertahankan jika validasi login adalah aturan domain yang perlu dipakai lintas UI. |
| `auth/data/repositories/auth_repository_impl.dart` | Pertahankan lokasinya, ganti mock dengan implementasi yang mendelegasikan ke remote data source dan token data source ketika backend tersedia. |
| `auth/presentation/providers/auth_providers.dart` | Pecah peran: provider DI (repository/use case) dan `AuthNotifier` boleh tetap satu feature, tetapi pindahkan network client/error mapping/token storage dari notifier. |
| `features/notes/**` | Tidak termasuk fitur auth/announcements pada prompt ini. Jangan hapus atau refactor sebagai bagian tugas ini; migrasi tersendiri jika Notes masih bagian aplikasi. |