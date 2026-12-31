# InkuSense — Rencana 03C-4b: Papan Bicara (SimbolKu)

Ditulis: 2026-12-21. Status: **DISETUJUI 2026-12-21 (K1–K7 sesuai usulan, 23 ikon) dan SELESAI di kode; belum diuji di HP.** Perbedaan dari rencana ada di bagian 8.

> **Untuk agen pelaksana:** pakai skill superpowers:executing-plans, kerjakan tugas berurutan. Langkah memakai kotak centang (`- [ ]`).

**Tujuan:** SimbolKu menjadi papan bicara 3 kolom yang membaca kartu dari skema baru, menyusun kalimat dengan pembuka yang benar, dan tetap bisa dipakai saat offline.

**Arsitektur:** `SimbolkuService` membaca empat tabel, membentuk `Board`, dan menyimpan cache seluruh papan. `SentenceComposer` (kelas murni tanpa UI) menentukan pembuka dan kalimat. `BoardSpeaker` membungkus `flutter_tts` supaya kegagalan suara terdeteksi. `SimbolkuPage` hanya menampilkan dan meneruskan ketukan.

**Teknologi:** Flutter 3.47.5, supabase_flutter, shared_preferences, flutter_tts 4.2.5, cached_network_image. Tidak ada dependency baru.

**Acuan:** `DATABASE_DESIGN.md` bagian 14, `DATABASE_SEED_PLAN.md`, mockup `tampilan_rancangan/`.

---

## 1. Keputusan K1–K7 (disetujui)

Spesifikasi dan mockup tidak menjawab hal-hal ini. Kolom kanan adalah jawabannya.

| # | Pertanyaan | Usulan |
|---|---|---|
| K1 | Ungkapan cepat tampil di tab mana? Di mockup dan seed hanya di Perasaan. | **Di semua tab.** Barisnya di atas tab, jadi bila hanya muncul di Perasaan, posisi tab dan grid bergeser setiap ganti tab. "Tolong bantu saya" juga selalu terjangkau. |
| K2 | Apa yang terjadi saat ungkapan diketuk? | **Isi strip diganti ungkapan itu dan langsung diucapkan.** Tombol Simpan lalu menyimpan kalimat yang sama. Kartu kata yang diketuk sesudahnya memulai kalimat baru. |
| K3 | Pembuka dihapus per kata atau sekaligus? | **Sekaligus** ("saya mau"), lewat tanda × pada pembuka. |
| K4 | Kapan strip dianggap "dikosongkan" sehingga pembuka muncul lagi? | **Saat tombol Kosongkan ditekan, atau kartu terakhir dihapus.** Menghapus pembuka saat belum ada kartu tidak dihitung; kalau dihitung, pembuka langsung muncul lagi. |
| K5 | Strip hanya berisi pembuka, lalu Ucapkan atau Simpan ditekan? | **Tidak diucapkan dan tidak disimpan.** Muncul pesan "Pilih kartu dulu." |
| K6 | `AndroidManifest.xml` belum punya izin melihat layanan suara (`TTS_SERVICE`). Dokumentasi flutter_tts mewajibkannya untuk Android 11 ke atas. Boleh ditambah satu blok `<intent>`? | **Ya.** Tanpa itu suara bisa gagal di sebagian HP. Tidak ada izin baru yang diminta ke pengguna. |
| K7 | Tombol "Ke Home" di bawah layar dihapus? | **Ya.** Panah kembali di atas fungsinya sama, dan ruangnya dipakai untuk kartu. |

## 2. Temuan saat membaca kode

- **Suara bisa gagal tanpa jejak.** Bila mesin suara tidak ada, `flutter_tts` menahan perintah `speak` dan tidak pernah menjawab. Error lain datang lewat callback yang belum dipasang SimbolKu. Karena itu perlu batas waktu dan penangan error.
- **Suara offline.** Kode sekarang memilih suara Indonesia pertama, yang bisa saja butuh internet. `flutter_tts` memberi penanda `network_required`, jadi suara lokal bisa diutamakan.
- **Kontras.** Putih di atas `AppColors.primary` (`#2C74E3`) hanya 4,45:1. Papan memakai `#1565C0` (5,75:1). `AppColors.primary` tidak diubah karena dipakai layar lain.
- **Akun operator** boleh membaca kartu nonaktif, dan pendamping boleh membaca kartu pribadi anaknya. Jadi filter "global dan aktif" harus ada di query, tidak cukup mengandalkan RLS.
- **Gambar belum ada.** Semua `image_path` di seed kosong dan bucket `content` belum dibuat (03C-3). Jalur gambar dibuat, tetapi baru bisa dibuktikan setelah bucket ada.

## 3. Tampilan

```
┌──────────────────────────────┐
│ ←          SimbolKu          │
├──────────────────────────────┤
│ [saya · mau ×] [makan]  ⌫ 🗑 │  strip kalimat          ┐
│ [ 🔊 Ucapkan      ] [Simpan] │                         ┘ selalu terlihat
├──────────────────────────────┤
│ (pita offline, bila perlu)   │  ┐
│ [ditemani][istirahat][bantu] │  │ ungkapan cepat
│ Semua Kebutuhan Kegiatan …   │  │ tab: menempel di atas saat digulir
│ ┌──────┐ ┌──────┐ ┌──────┐   │  │
│ │ ikon │ │ ikon │ │ ikon │   │  │ grid 3 kolom
│ │makan │ │minum │ │toilet│   │  │
│ └──────┘ └──────┘ └──────┘   │  ┘ bagian ini bisa digulir
└──────────────────────────────┘
```

- Tab memakai `Wrap`: di layar kecil atau huruf besar menjadi dua baris, sehingga keempat tab selalu terlihat.
- Label kartu mengikuti ukuran huruf sistem, maksimal dua baris, dan mengecil hanya bila tidak muat. Tidak pernah terpotong. Batasnya: di layar 320 dp, kata "berpakaian" paling besar sekitar 16 sp karena lebar kolom.
- Setiap tombol minimal 48 dp.

### Keadaan layar

| Keadaan | Tampilan |
|---|---|
| Memuat, belum ada cache | Indikator dan "Memuat kartu…" |
| Ada cache | Papan **langsung** tampil dari cache, lalu diperbarui di belakang layar |
| Pembaruan gagal, ada cache | Papan dan pita "Tidak tersambung. Memakai kartu yang tersimpan di HP." |
| Server kosong atau tidak lengkap, ada cache | Papan dan pita "Kartu terbaru belum tersedia. Memakai kartu yang tersimpan di HP." |
| Gagal, tanpa cache | "Kartu belum bisa dimuat. Periksa koneksi internet." dan tombol "Coba lagi" |
| Server kosong, tanpa cache | "Belum ada kartu." dan tombol "Coba lagi" |

Papan baru hanya dipasang bila strip masih kosong. Kalau anak sedang menyusun kalimat, papan baru disimpan ke cache dan dipakai saat SimbolKu dibuka lagi.

### Warna (`color_role`)

> Diperbarui 2026-12-31: warna di bagian ini sudah diganti. Yang berlaku ada di `DESAIN_TEMAN_BICARA.md` bagian 3.

Palet diganti setelah Bu Qori meminta warnanya "jangan sama". Teks label dan ikon `#1A1A1A` di semua kartu.

![Palet papan bicara](images/palet_papan_bicara.png)

| Peran | Latar | Kontras |
|---|---|---|
| orang | `#8AB8FF` biru | 8,6:1 |
| aksi | `#BCE55C` hijau | 12,0:1 |
| perasaan | `#FFAB4A` oranye | 9,3:1 |
| sosial | `#3FCFB4` toska | 8,9:1 |
| benda, atau peran tak dikenal | `#E6E0D8` krem | 13,3:1 |
| Tombol Ucapkan dan tab terpilih | `#1565C0`, teks putih | 5,75:1 |

- Jarak antarwarna terkecil (CIEDE2000) naik dari 12,3 di palet awal menjadi 25,1. Hanya `orang` yang biru.
- Bagi anak dengan buta warna merah-hijau, hijau (`aksi`) dan oranye (`perasaan`) tetap mirip (jarak 4,3 pada deuteranopia). Karena itu label dan ikon selalu tampil.

## 4. Ikon lokal yang diusulkan

Urutan: `image_path` → `icon_name` → tabel ini (dicocokkan dengan label huruf kecil) → `category_outlined`. Semua nama sudah dicek ada di Flutter 3.47.5.

| Label | Ikon `Icons.` | Label | Ikon `Icons.` |
|---|---|---|---|
| toilet | `wc_outlined` | takut ⚠ | `sentiment_very_dissatisfied_outlined` |
| mandi | `shower_outlined` | bingung | `psychology_alt_outlined` |
| lapar ⚠ | `ramen_dining_outlined` | capek ⚠ | `battery_1_bar_outlined` |
| pipis | `water_drop_outlined` | bosan | `sentiment_neutral_outlined` |
| BAB ⚠ | `airline_seat_recline_normal_outlined` | tenang | `self_improvement_outlined` |
| cuci tangan | `clean_hands_outlined` | selesai | `check_circle_outline` |
| sikat gigi ⚠ | `brush_outlined` | saya | `person_outlined` |
| ganti baju | `checkroom_outlined` | mau | `pan_tool_alt_outlined` |
| istirahat | `weekend_outlined` | merasa | `favorite_border` |
| berpakaian | `dry_cleaning_outlined` | Saya ingin ditemani | `people_outline` |
| pulang | `home_outlined` | Saya butuh istirahat | `weekend_outlined` |
| | | Tolong bantu saya | `volunteer_activism_outlined` |

- ⚠ = artinya kurang jelas untuk anak. Material Icons tidak punya sikat gigi atau kloset. Kartu ini sebaiknya mendapat gambar lebih dulu.
- 13 kartu lain memakai `icon_name` dari seed. `sarapan` dan `makan` sama-sama `restaurant_outlined`, jadi gambarnya kembar di tab Kegiatan. Karena `icon_name` didahulukan dan seed tidak boleh diubah, ini dibiarkan dan dicatat di `KNOWN_ISSUES.md`.

## 5. Batasan

- Nama menu tetap SimbolKu. Database, migration, dan seed tidak diubah. `.env` tidak dibaca.
- Tidak ada file yang dihapus. `simbol_model.dart`, `simbolku_service.dart`, `simbol_card.dart`, dan `category_chip.dart` ditulis ulang di tempat, jadi tidak ada file mati.
- Tidak ada `git add`, commit, atau push.
- Hanya permintaan GET ke empat tabel konten, dan hanya `simbolku_service.dart` yang menyebut nama tabelnya.
- Simpan tetap lewat tombol dan `RiwayatService.saveEvent(kind: RiwayatKind.simbolKu)`.
- Cache lama `simbolku_cache_data` tidak dibaca lagi dan tidak dihapus.

**Tidak dikerjakan di tahap ini:** Saran AI, kartu pribadi anak, kartu bersuara saat disentuh (roadmap 06), unggah gambar, dan mode Pengasuh.

## 6. Yang paling mungkin mengganggu pengguna

Tidak disebut di spesifikasi, tetapi diuji di tugas yang tertulis.

1. Jaringan lambat padahal cache ada: papan tampil langsung, tidak menunggu 15 detik (Tugas 6).
2. Papan baru datang saat anak menyusun kalimat: strip dan posisi kartu tidak berubah (Tugas 6).
3. Data server cacat sebagian (tautan ke kartu yang tidak ada, peran atau ikon tak dikenal, susunan pembuka hilang): papan tetap tampil dan cache baik tidak tertimpa (Tugas 1 dan 3).
4. HP tanpa mesin suara: pesan muncul dalam 5 detik, dan suara tidak tiba-tiba keluar sesudahnya (Tugas 5).
5. Layar ditutup saat memuat, berbicara, atau menyimpan: tidak ada error (Tugas 6).

---

## 7. Tugas

Perintah test: `flutter test --no-pub <file>` sebagai pengguna `ilhamfirmansyah`. Baseline: 171 test lulus, analyze 51 info. Setiap tugas: tulis test, pastikan gagal karena alasan yang benar, tulis kode, pastikan lulus, lalu jalankan seluruh test.

### Tugas 1: Model papan

**File:** ubah `lib/models/simbol_model.dart` (kelas baru ditambahkan; `SimbolModel` dan `simbolCategories` dibuang di Tugas 6). Baru: `test/support/seed_board.dart`, `test/simbolku/board_test.dart`.

**Menghasilkan:**
```dart
enum CardType { word, phrase, starter }
enum CardRole { orang, aksi, perasaan, sosial, benda }
enum StarterKey { mau, merasa, none }

class BoardCard {
  final String id, label; final String? spokenText, imagePath, iconName;
  final CardType type; final CardRole role;
  final StarterKey? starterOverride; final int sortOrder;
  String get speech; // spokenText ?? label
}
class BoardCategory { final String id, slug, name; final StarterKey defaultStarter; final int sortOrder; }

class Board {
  factory Board.fromRows({required List categories, required List cards,
      required List links, required List starters});
  List<BoardCategory> get categories;
  List<BoardCard> get phrases;
  List<BoardCard> wordsIn(String? categoryId);          // null = Semua
  List<BoardCard> starterCards(StarterKey key);         // none = []
  StarterKey starterFor(BoardCard card, String? categoryId);
  bool get isEmpty;     // tidak ada kartu kata
  bool get isComplete;  // ada kategori, ada kartu kata, semua pembuka yang dipakai punya susunan
}
```
`test/support/seed_board.dart` menghasilkan `Map<String, List<Map<String, dynamic>>> seedRows()` dengan mem-parsing `supabase/seed.sql`, supaya test selalu memakai seed yang sebenarnya.

- [x] Test:
  - seed terbaca 3 kategori, 36 kartu, 39 tautan, 4 susunan;
  - `wordsIn` = 14 Kebutuhan, 13 Kegiatan, 9 Perasaan, dan 30 di Semua dengan 30 id unik;
  - sembilan pertama di Semua: makan, minum, toilet, mandi, bermain, tidur, senang, sedih, tolong;
  - urutan Kebutuhan dimulai lapar, makan, minum;
  - `starterFor`: istirahat di Semua = mau, sakit di Kebutuhan = merasa, senang di Semua = merasa, tolong = none, dan kata tanpa kategori di Semua = none;
  - peran tak dikenal menjadi `benda`, `card_type` tak dikenal dilewati, tautan ke kartu atau kategori yang tidak ada diabaikan;
  - tanpa baris `starters`: `isComplete` false dan `isEmpty` false.
- [x] Implementasi `Board.fromRows`. Kartu diindeks per id sehingga tidak bisa dobel. Urut `sort_order`, lalu label.

### Tugas 2: Penyusun kalimat (kelas murni)

**File:** baru `lib/utils/sentence_composer.dart`, `test/simbolku/sentence_composer_test.dart`. Tidak mengimpor `package:flutter`.

**Menghasilkan:**
```dart
class SentenceComposer {
  SentenceComposer(this.board);
  final Board board;
  String? get categoryId;           // null = Semua
  List<BoardCard> get starter;      // pembuka yang tampil sekarang
  List<BoardCard> get cards;
  bool get canSpeak;                // cards tidak kosong
  bool get isPristine;              // tanpa kartu dan pembuka belum dihapus
  String get sentence;              // gabungan speech; '' bila !canSpeak
  void selectTab(String? categoryId);
  void add(BoardCard card);
  void removeLast();
  void removeStarter();
  void clear();
}
```

**Aturan:**

| Kejadian | Hasil |
|---|---|
| Strip kosong | Pembuka bawaan tab; Semua = `mau` |
| Kartu pertama | Pembuka = `board.starterFor(kartu, tab)`, lalu tetap sampai strip kosong, juga bila tab diganti |
| Kartu pertama berjenis `starter` | Tanpa pembuka otomatis |
| `removeStarter` | Pembuka hilang sampai strip dikosongkan (K4) |
| `removeLast` | Hapus kartu terakhir. Bila itu kartu satu-satunya, strip dianggap dikosongkan. Bila tinggal pembuka, sama dengan `removeStarter` |
| `clear` | Kartu habis dan pembuka muncul lagi |
| `add(phrase)` | Isi strip diganti ungkapan itu, tanpa pembuka |
| `add(word)` saat strip berisi ungkapan | Kalimat baru dimulai dari kartu itu |

- [x] Test kalimat untuk setiap kartu di setiap tab (66 kalimat, ditulis lengkap di test, bukan dihitung):
  - Kebutuhan: "saya merasa lapar", "saya mau makan", "saya mau minum", "saya mau pipis", "saya mau buang air besar", "saya mau cuci tangan", "saya mau mandi", "saya mau sikat gigi", "saya mau ganti baju", "saya mau istirahat", "saya merasa sakit", "tolong", "saya mau ke toilet", "selesai";
  - Kegiatan: "saya mau" + bangun, mandi, sikat gigi, berpakaian, sarapan, ke sekolah, belajar, bermain, makan, istirahat, pulang, tidur; dan "selesai";
  - Perasaan: "saya merasa" + senang, sedih, marah, takut, bingung, capek, bosan, sakit, tenang;
  - Semua: 30 kalimat; hasilnya sama dengan tab asal kartu.
- [x] Test aturan:
  - makan lalu senang = "saya mau makan senang";
  - Perasaan: senang, pindah ke Kebutuhan, makan = "saya merasa senang makan";
  - hapus pembuka, makan = "makan"; tambah minum = "makan minum";
  - hapus pembuka, ganti tab = pembuka tetap tidak ada;
  - hapus pembuka, makan, `removeLast` = pembuka muncul lagi; begitu juga dengan `clear`;
  - kartu starter mau lalu makan = "mau makan"; saya, mau, makan = "saya mau makan" tanpa dobel;
  - makan lalu ungkapan "Tolong bantu saya" = "Tolong bantu saya"; lalu minum = "saya mau minum";
  - hanya pembuka: `canSpeak` false dan `sentence` kosong.
- [x] Implementasi.

### Tugas 3: Service dan cache

**File:** ubah `lib/services/simbolku_service.dart`, `test/support/fake_backend.dart`, `test/services/offline_safety_test.dart`, `test/app/source_rules_test.dart`. Baru: `test/simbolku/simbolku_service_test.dart`.

**Menghasilkan:**
```dart
enum BoardRefreshStatus { updated, incomplete, empty, failed }
class BoardRefresh { final BoardRefreshStatus status; final Board? board; }

class SimbolkuService {
  static const cacheKey = 'papan_bicara_cache_v1';
  static const requestTimeout = Duration(seconds: 15);
  Future<Board?> readCache();       // null bila tidak ada, rusak, atau tidak lengkap
  Future<BoardRefresh> refresh();   // tidak pernah melempar error
  String? imageUrl(BoardCard card); // URL publik bucket 'content', null tanpa image_path
}
```

- Empat permintaan paralel dengan kolom yang disebut satu per satu. Satu gagal berarti semuanya gagal.
  - `card_categories`: `is_active = true`.
  - `communication_cards`: `owner_child_id is null` dan `is_active = true`.
  - `card_category_links` dan `starter_sequences`: tanpa filter; baris yang merujuk ke kartu di luar hasil diabaikan `Board`.
- Cache satu JSON: `{"version":1,"saved_at":…,"categories":[],"cards":[],"links":[],"starters":[]}`. Ditulis **hanya** untuk status `updated` (papan lengkap). Gagal menulis cache tidak menggagalkan papan.

- [x] Test:
  - `refresh` berhasil lalu `readCache` memberi papan yang sama;
  - query kartu memuat `owner_child_id=is.null` dan `is_active=eq.true`;
  - semua permintaan ke empat tabel adalah GET;
  - cache baik tidak berubah setelah masing-masing: koneksi putus, satu tabel error, hasil kosong, dan susunan pembuka hilang;
  - cache JSON rusak = `null` tanpa error; kunci lama `simbolku_cache_data` diabaikan;
  - backend tidak tersedia = `failed`;
  - `simbolku_data` tidak ada lagi di `lib/`, dan empat nama tabel hanya ada di `simbolku_service.dart`.
- [x] Implementasi. `FakeBackend` mendapat `boardRows`, `boardOffline`, dan `boardErrorTable`.

`getSimbols()` lama dibiarkan sampai Tugas 6 agar halaman lama tetap bisa dikompilasi; test aturan `simbolku_data` baru dinyalakan di Tugas 6.

### Tugas 4: Tema warna dan ikon

**File:** baru `lib/constants/card_role_colors.dart`, `lib/utils/card_icons.dart`, `test/simbolku/card_style_test.dart`. Ubah `lib/main.dart` (hanya `extensions:` di `ThemeData`).

**Menghasilkan:**
```dart
class CardRoleColors extends ThemeExtension<CardRoleColors> {
  static const light = CardRoleColors(...);          // nilai bagian 3
  static CardRoleColors of(BuildContext context);    // tema, atau light bila tidak ada
  Color background(CardRole role);
  final Color label, action, onAction;               // #1A1A1A, #1565C0, putih
}
IconData cardIcon(BoardCard card); // icon_name → tabel bagian 4 → Icons.category_outlined
```

- [x] Test:
  - kontras semua pasangan warna minimal 4,5:1, dihitung dengan rumus WCAG;
  - 36 kartu seed tidak ada yang memakai ikon cadangan;
  - `icon_name` dikenal menang atas label; `icon_name` tak dikenal jatuh ke label.
- [x] Implementasi.

### Tugas 5: Suara

**File:** baru `lib/services/board_speaker.dart`, `test/simbolku/board_speaker_test.dart`. Ubah `android/app/src/main/AndroidManifest.xml` (K6: `<intent><action android:name="android.intent.action.TTS_SERVICE"/></intent>` di dalam `<queries>`).

**Menghasilkan:**
```dart
enum SpeakOutcome { started, startedWithoutIndonesian, failed, noResponse, superseded }
class BoardSpeaker {
  static const startTimeout = Duration(seconds: 5);
  Future<SpeakOutcome> speak(String text); // tidak pernah melempar error
  Future<void> stop();
}
/// Suara id yang terpasang dan tidak butuh internet didahulukan; null bila tidak ada.
Map<String, String>? pickIndonesianVoice(List<dynamic> voices);
```

- Dianggap berhasil saat `speak.onStart` diterima, bukan saat `speak()` kembali.
- Setelah 5 detik tanpa jawaban: hasil `noResponse`, lalu `stop()` dikirim supaya suara yang tertahan tidak keluar belakangan.
- Dibuat oleh halaman, bukan singleton. `FlutterTts()` terakhir mengambil alih callback, jadi instance bersama bisa kehilangan pesan error setelah IsyaratKu dibuka.
- Kecepatan 0,5 dan nada 1,0 seperti sekarang.

| Hasil | Pesan |
|---|---|
| `failed` | "Suara tidak keluar. Periksa volume dan pengaturan Text-to-speech di HP, lalu coba lagi." |
| `noResponse` | "Mesin suara HP tidak menjawab. Pastikan aplikasi Text-to-speech terpasang dan aktif, lalu coba lagi." |
| `startedWithoutIndonesian` | "Suara Bahasa Indonesia belum terpasang, jadi pengucapannya bisa berbeda." (sekali per kunjungan) |

- [x] Test dengan channel `flutter_tts` palsu: onStart, onError, tanpa jawaban (lalu `stop` terkirim), `PlatformException`, dua `speak` beruntun (yang pertama `superseded`), tanpa bahasa Indonesia, dan pemilihan suara (lokal menang atas `network_required = 1`; `notInstalled` dilewati).
- [x] Implementasi.

Batas: volume HP yang nol tidak bisa dideteksi tanpa plugin tambahan.

### Tugas 6: Halaman

**File:** tulis ulang `lib/pages/simbolku_page.dart`, `lib/widgets/simbol_card.dart`, `lib/widgets/category_chip.dart`. Baru: `lib/widgets/card_picture.dart`, `lib/widgets/sentence_strip.dart`, `test/support/roboto.dart`, `test/simbolku/simbolku_page_test.dart`. Ubah `test/app/offline_smoke_test.dart`. Buang `SimbolModel`, `simbolCategories`, dan `getSimbols()`.

**Menghasilkan:**
```dart
class CardPicture extends StatelessWidget { /* card, imageUrl, size: gambar, bila gagal ikon */ }
class SimbolCard extends StatelessWidget { /* card, imageUrl, onTap */ }
class SentenceStrip extends StatelessWidget { /* composer, onRemoveStarter, onRemoveLast, onClear */ }
/// Ukuran huruf terbesar (≤ desired) agar label muat di maxWidth dalam maxLines
/// tanpa memotong kata.
double fitLabelFontSize({required String label, required double maxWidth,
    required double desired, required TextStyle style, int maxLines = 2, double min = 10});
```

- Susunan: `Column[strip, baris Ucapkan + Simpan, Expanded(CustomScrollView[pita, ungkapan, PinnedHeaderSliver(tab), SliverGrid 3 kolom])]`. Tinggi sel dihitung dari ukuran huruf sistem.
- Baris ungkapan: lebar sel sepertiga layar, sehingga tiga ungkapan terlihat tanpa menggulir. Lebih dari tiga digulir ke samping.
- Ganti tab menggulir grid ke atas. Strip bergulir otomatis ke kartu terbaru.
- Satu variabel `composer.sentence` dipakai untuk Ucapkan dan Simpan. Nama `_simpanKeHistori` dan pola `_isSaving ? null : _simpanKeHistori` dipertahankan (dijaga `source_rules_test`).
- Kartu dan tab diberi `Semantics` (tombol, label, tab terpilih).

- [x] Test alur dengan `FakeBackend`:
  - toilet lalu Ucapkan: yang diterima TTS "saya mau ke toilet"; Simpan: `text_content` sama persis dan `kind` = `symbol_sentence`;
  - ungkapan diketuk: langsung diucapkan utuh, Simpan menyimpan teks yang sama;
  - hanya pembuka: "Pilih kartu dulu.", tidak ada permintaan simpan;
  - suara gagal: pesan bagian Tugas 5 tampil dan strip tidak berubah;
  - tidak ada kolom pencarian; di Semua tepat 30 kartu tanpa duplikat;
  - warna kartu sakit sama di Kebutuhan, Perasaan, dan Semua.
- [x] Test keadaan: enam baris tabel "Keadaan layar", "Coba lagi" berhasil setelah jaringan kembali, cache tampil saat server ditahan, papan baru tidak dipasang saat strip berisi, dan halaman ditutup saat memuat, berbicara, atau menyimpan.
- [x] Test layar kecil dengan font Roboto asli: 320×568, 360×640, dan 412×915, masing-masing skala huruf 1,0, 1,3, dan 2,0. Tidak ada overflow, semua label tampil tanpa terpotong, tiga kolom, empat tab terlihat, dan minimal satu baris kartu utuh terlihat tanpa menggulir. Di 360×800 skala 1,0 sembilan kartu terlihat.
- [x] Implementasi.

### Tugas 7: Verifikasi dan dokumentasi

- [x] `flutter test` seluruhnya dan `flutter analyze` (tanpa error, warning, atau info baru).
- [x] Uji mutasi: rusak satu per satu lalu pulihkan. Sasaran: filter kartu global, filter aktif, penjaga cache, pembuka dari kartu pertama, `removeStarter`, ungkapan tanpa pembuka, `spoken_text`, batas waktu suara, dan papan baru saat menyusun.
- [x] `git status`: tidak ada perubahan di `supabase/`, `.env`, `pubspec.lock`, alarm, atau IsyaratKu. Tidak ada yang di-stage. Pemilik file `ilhamfirmansyah`.
- [x] Perbarui `KNOWN_ISSUES.md` (M-21, M-01, H-06, ikon kembar dan ikon ⚠), `TECHNICAL_ARCHITECTURE.md`, `DATABASE_DESIGN.md` 14.4–14.5 (jawaban K1–K5), `DATABASE_IMPLEMENTATION_PLAN.md`, roadmap, dan `DEVELOPMENT_LOG.md` dengan langkah uji di HP.

### Yang hanya bisa dibuktikan di HP

Suara asli (online dan mode pesawat), pembacaan RLS dari Singapore dengan akun biasa dan tamu, warna dan ukuran di layar nyata, serta gambar setelah bucket `content` ada.

## 8. Perbedaan dari rencana

| Rencana | Yang dibuat | Alasan |
|---|---|---|
| Palet awal | Palet baru di bagian 3 | Permintaan Bu Qori |
| Strip kosong setelah ungkapan | Pembuka yang sudah dihapus tetap hilang setelah ungkapan diketuk | K4 hanya menghitung tombol Kosongkan dan penghapusan kartu terakhir |
| — | `BoardSpeaker` memeriksa daftar mesin suara dulu; bila kosong, `speak` tidak dikirim | Dari kode plugin, `speak` tanpa mesin suara ditahan selamanya, dan panggilan kedua bisa berulang tanpa akhir. Belum dibuktikan di HP |
| — | Papan tidak lengkap tanpa cache tetap tampil, dengan pita "Sebagian kartu belum tersedia. Kalimat bisa tampil tanpa pembuka." | Lebih berguna daripada layar kosong |
| Huruf mengikuti sistem di semua bagian | Strip dan ungkapan cepat paling besar 1,3× | Supaya di 320×568 tetap ada satu baris kartu utuh |
| — | Mengetuk kartu hanya membangun ulang strip, bukan grid | 1.076 → 133 widget per ketukan |
| Label di dalam `simbol_card.dart` | File baru `lib/widgets/fit_label.dart` | Dipakai kartu, tab, dan strip |
| Satu file test halaman | Tata letak dipisah ke `simbolku_layout_test.dart` | Berjalan paralel |
