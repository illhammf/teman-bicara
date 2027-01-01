# InkuSense — Arsitektur Teknis

Terakhir diperbarui: 2027-01-01 (CaptionKu dan menu hapus JadwalKu). Isi berasal dari pembacaan source code; yang sudah diuji, termasuk di HP, disebut di `DEVELOPMENT_LOG.md`.

## 1. Struktur folder

```text
lib/                          (± 18.100 baris Dart)
├── main.dart                 inisialisasi + root app
├── constants/                palet, tema, warna dan gambar per fitur, warna kartu per peran, variabel env
├── models/                   8 file model
├── services/                 21 file service (akses Supabase / lokal / notifikasi / suara / pengaturan)
├── screens/                  layar utama + auth/
├── pages/                    simbolku_page.dart
├── utils/                    penyusun kalimat, gambar dan ikon kartu, validasi, UUID
├── widgets/                  papan bicara, maskot, balon bicara, animasi, dan komponen bersama lain
└── features/
    ├── ingatku/              data / domain / presentation (berlapis)
    └── isyaratku/            providers / services / screens / widgets
plugins/hand_landmarker/      plugin MediaPipe yang di-vendor (menambah handedness)
assets/                       audio, fonts (Nunito), images, ml (model TFLite SIBI & BISINDO)
tool/gambar/                  pembuat logo dan gambar kartu (Node.js, tidak ikut ke aplikasi)
tool/suara/                   pembuat efek suara (Python, tidak ikut ke aplikasi)
```

`test/` berisi test konfigurasi, inisialisasi, mode offline, autentikasi (`test/auth/`), profil anak dan riwayat (`test/services/`, `test/widgets/`), papan bicara (`test/simbolku/`, memakai isi `supabase/seed.sql`), jadwal dan alarm (`test/jadwalku/`), CaptionKu (`test/captionku/`), kuis (`test/ingatku/`), semua layar di tiga ukuran dan di mode gelap (`test/app/all_screens_test.dart`), serta aturan sumber kode (`test/app/source_rules_test.dart`). Server palsu: `test/support/fake_auth.dart` dan `fake_backend.dart` (SDK asli, hanya lapisan HTTP yang diganti). `test/support/fake_alarm.dart` menggantikan sisi Android plugin alarm, dan `fake_speech.dart` menggantikan pengenal suara Android. Skema database ada di `supabase/` (Tahap 03C-1). Belum ada CI.

## 2. Pola arsitektur

Arsitektur **campuran**:

| Modul | Pola |
|---|---|
| IngatKu | Berlapis: datasource → repository (interface) → provider → UI |
| IsyaratKu | Feature-first: provider + service singleton |
| Modul lain | UI (`StatefulWidget`) memanggil service singleton langsung |

- **State management:** `provider` hanya untuk IngatKu (global, di `main.dart`) dan IsyaratKu (lokal di layarnya). Sisanya `setState`.
- **Dependency injection:** tidak ada container. Hanya IngatKu yang menerima dependency lewat constructor.
- **Tema dan efek suara:** `AppSettings` (`ChangeNotifier` tunggal, tersimpan di `SharedPreferences`) didengarkan `MaterialApp` di `main.dart`. Warna yang berganti mengikuti tema diambil dari `context.colors`. `SoundFx` memutar efek suara dan senyap sampai `SoundFx.init()` dipanggil di `main()`.
- **Navigation:** imperatif (`Navigator.push` + `MaterialPageRoute`), tanpa named route/router. `navigatorKey` global dipakai untuk layar alarm.
- **Alarm JadwalKu:** `jadwalku_schedules` adalah satu-satunya sumber. `JadwalAlarm.sync()` (`services/jadwal_alarm.dart`) menghitung bunyi berikutnya dari jadwal (`planRings`), lalu memasang yang kurang dan menghentikan yang tidak ada lagi. Dipanggil saat aplikasi dibuka, saat jadwal berubah, dan saat alarm berbunyi. `services/alarm_ring_listener.dart` membuka `AlarmRingScreen` untuk setiap alarm yang berbunyi. Ikon notifikasinya `res/drawable/ic_notifikasi.xml`, dipanggil lewat nama, jadi harus tetap terdaftar di `res/raw/keep.xml`.
- **Teks CaptionKu:** `CaptionTranscript` (`utils/caption_transcript.dart`) menyimpan kalimat yang sudah selesai terpisah dari yang sedang diucapkan. Jeda 3 detik atau lebih menjadi satu baris kosong. Layarnya mendengar lagi setiap kali Android selesai dengan satu kalimat, sampai "Berhenti" ditekan.
- **Error handling:** tidak seragam; banyak `catch` yang mengembalikan `[]`/`null` tanpa memberi tahu pengguna.
- **Nama aplikasi:** judul aplikasi dan tulisan nama besar (`widgets/app_name_text.dart`) memakai `AppConstants.appName`. Teks kalimat menulis "Teman Bicara" langsung. `test/app/app_name_test.dart` gagal bila nama lama muncul lagi di teks layar. `AppNameText` menggantikan `logo_inkusense.png` sampai logo baru ada.
- **File besar:** `screens/jadwalku_screen.dart` (1.826 baris) memuat UI, rekaman, pemutaran audio, penjadwalan, dan persistensi.

## 3. Alur startup

```mermaid
flowchart TD
    A[main] --> B[Alarm.init, kunci portrait]
    B --> C["dotenv.load('.env', opsional)<br/>error ditangkap"]
    C --> D["SupabaseService.initialize(url, anonKey)"]
    D --> V{Terisi, URL valid,<br/>bukan secret key?}
    V -- tidak --> F[BackendStatus tetap false]
    V -- ya --> I{Supabase.initialize berhasil?}
    I -- tidak --> F
    I -- ya --> E[BackendStatus = true]
    E --> G[Notifikasi + SharedPreferences]
    F --> G
    G --> H[IngatkuRepository + syncBackground]
    H --> S[SplashScreen]
```

Aturan akses:

- Hanya `SupabaseService.initialize` yang menginisialisasi SDK dan mengubah `BackendStatus`; panggilan kedua diabaikan.
- Kode lain memakai `SupabaseService().client` (melempar `StateError` bila offline) atau `.currentUser` / `.clientOrNull` (null bila offline).
- Service menyimpan client sebagai **getter**, bukan field, sehingga aman dibuat saat offline.
- Pengecualian: `splash_screen.dart` memakai `Supabase.instance` setelah memeriksa `BackendStatus`. Test `offline_safety_test.dart` menolak pemakaian baru di luar daftar ini.

## 4. Alur autentikasi

```mermaid
flowchart TD
    S[Splash: tombol mulai] --> Q{Backend tersedia?}
    Q -- tidak --> O[Onboarding]
    Q -- ya --> R{Ada session?}
    R -- ya --> GA["Gerbang anak<br/>(appStart)"]
    R -- tidak --> O
    O --> L[Login]
    L -->|email / Google sukses| GL["Gerbang anak<br/>(afterLogin)"]
    L -->|tamu| H[Home]
    L --> G[Register] -->|session langsung| GL
    G -->|perlu verifikasi email| L
    GA --> H
    GL --> H
    H -->|logout, sesi dicabut| E["event signedOut"]
    E --> L
```

| Komponen | Isi |
|---|---|
| `AuthService` | email sign-in/up, Google (`signInWithIdToken`), anonymous, sign-out |
| `lib/utils/auth_validators.dart` | validasi email dan password (login: tidak kosong; password baru: minimal 6) |
| `auth_error_message.dart` | error SDK → pesan Bahasa Indonesia tanpa detail internal |
| `auth_local_storage.dart` | hanya `saved_email`; menghapus `saved_password` lama |
| `auth_session_listener.dart` | dipasang di `main.dart`; `signedOut` setelah ada sesi → Login, tumpukan navigasi dikosongkan |

**Sesi.** Disimpan dan dipulihkan sepenuhnya oleh `supabase_flutter` (SharedPreferences, tidak terenkripsi; lihat M-13). Aplikasi tidak menyimpan token sendiri.

**Password.** Hanya ada di memori form dan permintaan HTTPS ke Supabase Auth. Tidak disimpan dan tidak dicetak.

**Logout.** `AuthService.signOut()`: Supabase lebih dulu (SDK menghapus sesi lokal sebelum memberi tahu server), lalu Google secara best-effort. Navigasi dilakukan listener, bukan layar pemanggil.

**Offline.** Login/register tidak pernah dianggap berhasil tanpa server; pengguna mendapat pesan bahwa autentikasi butuh koneksi. Tidak ada autentikasi lokal. Tanpa backend dan tanpa sesi, Home tidak dapat dicapai. Logout offline tetap mengeluarkan pengguna di perangkat (M-14).

**Google dan tamu.** Implementasi dipertahankan, belum diuji terhadap project asli. Google menolak lebih awal bila `GOOGLE_WEB_CLIENT_ID` kosong. Keduanya **NEEDS USER ACTION**.

Belum ada: reset password, deep link verifikasi email.

**Hapus akun.** Belum tersedia sampai Edge Function `delete-account` (03C-5). `ProfileService.deleteAccount()` melempar `AccountDeletionUnavailableException` tanpa permintaan jaringan; layar Keamanan menampilkan pesan "belum tersedia" dan pengguna tetap masuk.

### 4.1 Gerbang profil anak (03C-4a)

`ChildGateScreen` menjalankan `ChildGate.decide()` lalu selalu berakhir di Home. Layar ini tidak pernah mengunci pengguna.

| Kondisi | Hasil |
|---|---|
| Backend mati, belum login, atau tamu | Home, tanpa memuat daftar anak |
| `appStart` dan ada anak aktif tersimpan | Home langsung; daftar anak diperiksa di latar belakang |
| Daftar gagal dimuat, ada anak tersimpan | Home dengan anak tersimpan |
| Daftar gagal dimuat, tanpa anak tersimpan | Home dengan pesan |
| Anak tersimpan tidak ada di daftar | Pilihan dihapus, lalu alur memilih di bawah |
| 0 anak | Layar buat profil (`WelcomeProfileScreen`, hanya nama panggilan); bila pernah "Nanti saja" → Home |
| 1 anak | Dipilih otomatis → Home |
| Lebih dari 1 anak | `PilihAnakScreen`. Saat `appStart` dan pernah "Nanti saja" → Home |

- **Anak aktif** disimpan di perangkat per akun (`ActiveChildStore`: `active_child_<userId>`, `child_setup_skipped_<userId>`). Tidak dihapus saat logout; aplikasi hanya membaca kunci milik akun yang sedang masuk.
- **Pemeriksaan latar belakang** (`HomeScreen.activeChildCheck`): bila anak aktif ternyata sudah tidak ada, pesan tampil dan gerbang dibuka ulang dengan daftar terbaru, hanya bila Home sedang tampil.
- **Membuat anak**: RPC `create_child_profile`, tidak pernah diulang otomatis (tidak idempoten). Setelah koneksi putus, daftar anak dimuat ulang dan dibandingkan dengan daftar sebelumnya. Bila daftar juga gagal dimuat, tombol berubah menjadi "PERIKSA ULANG" dan RPC tidak dikirim lagi.
- **Profil** punya bagian "Profil Anak" untuk mengganti atau menambah anak.

## 5. Konfigurasi environment

Variabel yang dibaca `AppConstants`: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`, `GOOGLE_IOS_CLIENT_ID`. Nilainya tidak boleh ditulis di dokumentasi.

- `.env` terdaftar di `flutter.assets`: **file harus ada** saat build (boleh bernilai kosong). Di-ignore Git.
- `.env.example` adalah templat tanpa nilai dan boleh di-commit.
- `AppConstants` mengembalikan string kosong bila dotenv belum atau gagal dimuat.
- Petunjuk lengkap ada di `README.md`.

Apa pun yang dibundel sebagai asset ikut masuk APK. Karena itu hanya anon/publishable key yang boleh dipakai (dengan RLS aktif), **tidak pernah** `service_role`/secret key. Penolakan secret key saat inisialisasi tidak mencegah nilainya terbundel.

## 6. Tabel yang dipakai kode

Skema resmi ada di `supabase/migrations/` (rancangan: `DATABASE_DESIGN.md`). Tabel di bawah adalah yang **dipakai kode aplikasi** setelah 03C-4b.

| Tabel / RPC | Kolom yang dipakai kode | Operasi | Pemakai |
|---|---|---|---|
| `profiles` | id, full_name, phone | select; update hanya `full_name`, `phone` (tanpa email, tanpa insert) | ProfileService |
| `kontak_pendamping` | id, user_id, nama, nomor_telepon, hubungan, created_at | CRUD | ProfileService |
| `child_profiles` | id, display_name (urut `created_at`) | select | ChildProfileService |
| RPC `create_child_profile` | `p_display_name` → uuid | rpc, tanpa ulang otomatis | ChildProfileService |
| `communication_events` | id (UUID klien), child_id, kind, text_content, sign_mode, occurred_at (UTC) | upsert `ignoreDuplicates` (ON CONFLICT DO NOTHING), select, delete | RiwayatService |
| `quiz_attempts` | id (UUID klien), child_id, score (0–100), total_questions (> 0), occurred_at (UTC) | sda | RiwayatService |
| `ingatku_data` | id, kategori, nama_objek, deskripsi, cara_penggunaan, gambar_url, pertanyaan, pilihan_a–d, jawaban_benar | select | IngatKu |
| `card_categories` | id, slug, name, default_starter, sort_order; filter `is_active` | select | SimbolkuService |
| `communication_cards` | id, card_type, label, spoken_text, starter_override, color_role, image_path, icon_name, sort_order; filter `owner_child_id is null` dan `is_active` | select | SimbolkuService |
| `card_category_links` | card_id, category_id, sort_order | select | SimbolkuService. Tautan ungkapan cepat belum dipakai untuk tampilan (K1) |
| `starter_sequences` | starter_key, position, card_id | select | SimbolkuService |
| `tutorial_isyaratku_data` | id (int), tipe_isyarat, judul, image_url | select | TutorialIsyaratService |
| `isyaratku_kamus` | kata | select | DictionaryService |

- **Pemetaan riwayat:** SimbolKu → `symbol_sentence`, EkspresiKu → `tts_text`, CaptionKu → `speech_caption`, IsyaratKu → `sign` + `sign_mode` (SIBI/BISINDO), IngatKu → `quiz_attempts`. JadwalKu tidak lagi menulis riwayat.
- **Aturan tulis:** `created_at` dan `recorded_by` tidak dikirim (diisi server). `text_content` maksimal 5000 karakter; teks lebih panjang ditolak dengan pesan, tidak dipotong. Satu kali kirim ulang dengan `id` yang sama bila koneksi putus.
- **Memuat:** dua query paralel, masing-masing `order(occurred_at desc)` dan `limit(200)`. Bila batas tercapai, baris yang lebih tua dari baris tertua tabel terpotong disembunyikan dan layar menampilkan "Menampilkan riwayat terbaru". Data lama tidak dihapus.
- **Tidak dipakai lagi:** tabel `riwayat_*` dan RPC `delete_user_account`.

## 7. Datasource lokal & remote

| Data | Remote | Lokal | Fallback |
|---|---|---|---|
| IngatKu | `ingatku_data` | SharedPreferences `CACHED_INGATKU_DATA` | cache-first, refresh di background |
| SimbolKu | empat tabel papan (bagian 6) | `papan_bicara_cache_v1` (seluruh papan) | cache-first, diperbarui di belakang layar; cache hanya diganti papan yang lengkap |
| Tutorial isyarat | `tutorial_isyaratku_data` | `tutorial_isyaratku_cache_<tipe>` | remote-first, cache bila gagal |
| Kamus isyarat | `isyaratku_kamus` | `isyaratku_kamus_cache` | cache-first |
| Jadwal | — | `jadwalku_schedules` | lokal saja |
| Riwayat, kontak, profil, profil anak | Supabase | — | tidak ada; gagal memuat ditampilkan sebagai gagal, bukan "belum ada data" |
| Anak aktif, pilihan "Nanti saja" | — | `active_child_<userId>`, `child_setup_skipped_<userId>` | dipakai saat offline |
| Email terakhir | — | `saved_email` (password tidak disimpan) | — |

Tidak ada bundled content: pada instalasi pertama tanpa jaringan, SimbolKu dan IngatKu kosong. `LocalDbService` (sqflite, tabel `activities` dan `ingatku_scores`, flag `is_synced`) tidak direferensikan di mana pun.

## 8. Pipeline IsyaratKu

Kamera (`ResolutionPreset.medium`) → `LandmarkService` (MediaPipe, GPU lalu CPU; 1 tangan SIBI = 63 fitur, 2 tangan BISINDO = 126) → `GestureRecognitionService` (TFLite + min-max scaler, ambang 0,70) → stabil 10 frame → huruf → kalimat → TTS. Post-processor BISINDO dinonaktifkan sementara (TODO). Pemrosesan di perangkat; akurasi model UNKNOWN.

**Aset model.** `pubspec.yaml` mendaftarkan 6 file satu per satu: `.tflite`, label, dan scaler untuk SIBI dan BISINDO, sesuai `SignLanguageAssetConfig`. Entri folder `assets/ml/` tidak dipakai karena tidak menyertakan isi subfolder. `hand_landmarker.task` tidak didaftarkan: plugin `hand_landmarker` memuat salinan di aset Android-nya sendiri. `test/isyaratku/ml_assets_test.dart` memastikan setiap path di konfigurasi ada di bundle dan bisa dibaca.

**Pemuatan model.**
- `loadModelForMode` lewat `SerialLatestLoader`: tidak pernah ada dua pemuatan yang berjalan bersamaan. Permintaan yang sudah digantikan sebelum mulai dilewati. Pemuatan yang sedang berjalan hanya dipasang bila modenya masih yang terakhir diminta; kalau tidak, interpreternya ditutup.
- Model, label, dan scaler dimuat ke variabel lokal dan baru dipasang bersamaan setelah valid.

**Status di layar.**
- `IsyaratKuProvider.modelStatus` bernilai `loading`, `ready`, atau `failed`.
- Hanya permintaan pemuatan terakhir yang boleh mengubah status.
- `ModelStatusBanner` di bawah kamera menampilkan "Memuat model …", atau pesan gagal beserta tombol "Coba lagi" (`retryModel`).
- `processLandmarks` tidak memproses landmark bila model untuk mode aktif belum siap. Prediksi, ambang, dan stabilisasi tidak berubah.
- Setelah provider di-dispose, `notifyListeners` diabaikan. Ini mencegah error ketika pemuatan model atau penyimpanan riwayat selesai setelah layar ditutup.

## 9. Konfigurasi Android

| Item | Nilai |
|---|---|
| AGP / Kotlin / Gradle | 8.11.1 / 2.2.20 / 8.14.3 |
| compileSdk, minSdk | mengikuti Flutter |
| targetSdk | **33** |
| Java | 11, core library desugaring |
| Signing release | dari `android/key.properties`; bila tidak ada, release tidak ditandatangani |
| Permission | RECORD_AUDIO, INTERNET, CAMERA, RECEIVE_BOOT_COMPLETED, WAKE_LOCK, VIBRATE, SCHEDULE_EXACT_ALARM, USE_EXACT_ALARM, POST_NOTIFICATIONS, USE_FULL_SCREEN_INTENT, FOREGROUND_SERVICE(_MEDIA_PLAYBACK) |

## 10. Rekomendasi arsitektur target (usulan, belum ada di kode)

Bertahap, tanpa menulis ulang aplikasi:

1. **Satu pintu akses backend.** Sudah diterapkan pada Tahap 01.
2. **Pola IngatKu sebagai acuan** (datasource → repository → provider) untuk SimbolKu lebih dulu, karena SimbolKu inti AAC. Modul lain dimigrasikan hanya saat disentuh.
3. **Offline-first:** konten dasar dibundel; sinkronisasi menyusul.
4. **Skema database sebagai migration** di `supabase/migrations/`, RLS aktif di semua tabel.

```mermaid
flowchart LR
    UI --> P[Provider] --> R[Repository]
    R --> L[(Lokal: cache + konten bawaan)]
    R --> M[(Supabase + RLS)]
```

Usulan model data yang perlu dirancang bila caregiver disetujui (belum ada): peran pengguna, relasi caregiver–anak, kartu komunikasi milik per anak, dan bucket gambar privat.
