# Desain Tampilan Teman Bicara

Ditulis: 2026-12-31, diperbarui 2027-01-01. Status: disetujui 2026-12-31. Kemajuan pengerjaan ada di `PROGRESS.md`.

## 1. Tujuan

Bu Qori meminta aplikasi tidak terlihat seperti InkuSense: nama, warna, logo, dan gambar baru. Yang didahulukan adalah papan simbol, dengan gambar kartu buatan sendiri mengikuti mockup di `tampilan_rancangan/`.

Tidak termasuk: bilah bawah dan tombol "Pengasuh" di mockup, karena keduanya mengubah alur aplikasi, bukan hanya tampilan. Logika alarm (JadwalKu) dan deteksi isyarat (IsyaratKu) tidak disentuh; di IsyaratKu hanya tampilan dan nyala-matinya kamera yang diperbaiki. Database tidak diubah.

## 2. Pilihan yang dipertimbangkan

| Cara membuat gambar | Kelebihan | Kekurangan |
|---|---|---|
| **A. Digambar sendiri lewat kode SVG (dipilih)** | Tokoh selalu sama, bebas hak cipta, bisa diedit, tampil tanpa internet | Lebih sederhana daripada mockup |
| B. Dibuat dengan AI | Lebih mirip mockup | Tokoh sulit dibuat sama di 36 kartu |

## 3. Warna

Semua ada di `lib/constants/app_colors.dart`, kecuali warna kartu di `lib/constants/card_role_colors.dart`. Ada dua kelompok:

- `AppColors`: sama di tema terang dan gelap, untuk latar tombol dan hiasan.
- `context.colors` (`TemanColors`): berganti mengikuti tema, untuk latar layar, kartu, tulisan, dan garis.

| Kegunaan | Terang | Gelap |
|---|---|---|
| Tombol utama, tab terpilih | ungu `#6C4CE0`, teks putih | sama |
| Tombol kedua, hiasan | kuning `#FFC83D`, teks `#2A2238` | sama |
| Latar layar | krem `#FFF8EC` | ungu malam `#1B1629` |
| Kartu, kotak isian, dialog | putih | `#2A2340` |
| Tulisan | `#2A2238` | `#F7F2FF` |
| Tulisan kedua | `#645C78` | `#C3B9DA` |
| Ungu untuk tulisan dan ikon | `#6C4CE0` | `#C3B3FF` |

Kontras tulisan minimal 4,5:1 di kedua tema, dijaga `test/app/look_test.dart`. Setiap layar juga diperiksa kontrasnya di mode gelap oleh `test/app/all_screens_test.dart`.

Warna kartu dan warna fitur sengaja tetap cerah di mode gelap, supaya anak mengenali warna yang sama.

![Mode gelap](images/tampilan_mode_gelap.png)

Warna kartu mengikuti mockup, dibuat sedikit lebih kuat supaya kelimanya berbeda jelas:

| Peran | Contoh kartu | Warna | Kontras teks |
|---|---|---|---|
| orang | saya | biru `#92C0FF` | 8,1:1 |
| aksi | makan, minum, mandi | hijau `#C2ED78` | 11,3:1 |
| perasaan | senang, sedih | oranye `#FFBC66` | 9,1:1 |
| sosial | tolong, selesai | toska `#66DAC6` | 9,0:1 |
| benda | toilet | krem `#F4E6D8` | 12,4:1 |

Warna kartu ditentukan oleh `color_role` di database, jadi beberapa kartu berbeda dari mockup. Contohnya, toilet krem (di mockup hijau) dan lapar oranye (di mockup hijau). Menyamakannya berarti mengubah seed.

## 4. Logo dan huruf

- Logo: dua balon bicara yang tersenyum dan bersentuhan, ungu dan kuning. Balonnya juga menjadi maskot di semua layar.
- Ikon aplikasi Android: logo di atas latar ungu. Ikon iOS dan web belum diganti.
- Huruf: Nunito (SIL Open Font License 1.1), disertakan di `assets/fonts/` sehingga tidak perlu internet.

![Logo dan contoh kartu](images/contoh_gambar_baru.png)

Papan SimbolKu dengan tampilan baru:

![SimbolKu baru](images/papan_bicara_baru.png)

## 5. Aturan gambar kartu

- Satu tokoh anak untuk semua kartu orang dan perasaan: rambut cokelat, baju ungu berkerah kuning. Bagiannya ada di `tool/gambar/tokoh.mjs`.
- Garis tepi tebal dan tepi putih seperti stiker, supaya jelas di semua warna kartu dan di ukuran kecil.
- Benda tidak diberi wajah, supaya tidak terbaca sebagai perasaan. Pengecualiannya gigi di "sikat gigi", mengikuti mockup.
- Ke-36 kartu sudah bergambar sejak 2027-01-01.
- Urutan yang tampil di kartu: gambar dari server (`image_path`), gambar bawaan aplikasi, lalu ikon.

![Semua kartu](images/semua_kartu.png)

| Kartu | Gambar | | Kartu | Gambar |
|---|---|---|---|---|
| saya | anak menunjuk dirinya | | belajar | buku terbuka dan pensil |
| mau | tangan terangkat ke arah bintang | | pulang | anak di depan rumah |
| merasa | anak dan balon pikiran berisi hati | | senang | tertawa, kedua tangan naik |
| makan | mangkuk nasi dan lauk | | sedih | air mata |
| minum | gelas air dengan sedotan | | marah | alis turun, gigi terkatup, asap |
| toilet | kloset | | takut | mata membelalak, gemetar |
| mandi | anak di bak berbusa, pancuran | | bingung | tangan di dagu, tanda tanya |
| bermain | bola dan balok | | capek | menguap, keringat |
| tidur | anak berselimut, "zzz" | | bosan | dagu bertumpu di tangan |
| lapar | anak membayangkan makanan | | sakit | kompres dan termometer |
| pipis | anak membayangkan kloset | | tenang | mata terpejam, tersenyum |
| BAB | anak duduk di kloset | | tolong | tangan terulur |
| cuci tangan | dua tangan di bawah keran | | selesai | dua bendera kotak-kotak |
| sikat gigi | sikat dan gigi tersenyum | | Saya ingin ditemani | dua anak berdampingan |
| ganti baju | kaus dan panah berputar | | Saya butuh istirahat | anak berbaring di tempat tidur |
| istirahat | anak bersandar di sofa | | Tolong bantu saya | dua tangan saling meraih |
| bangun | anak meregangkan badan, matahari | | berpakaian | kaus dan celana |
| sarapan | mangkuk sereal, susu, matahari | | ke sekolah | anak dengan tas punggung |

Di mockup, BAB dan toilet memakai gambar yang sama, begitu juga beberapa pasangan lain. Di sini setiap kartu dibuat berbeda supaya anak bisa membedakannya.

## 6. Gaya semua layar

Ciri utamanya balon bicara bergaris tepi tebal: maskot menyapa, menjelaskan layar kosong, dan memberi selamat lewat balon itu.

![Tampilan semua layar](images/tampilan_semua_layar.png)

Setiap fitur punya satu warna dan satu gambar, dipakai di Beranda, judul layar, Riwayat, dan InformasiKu. Semuanya diatur di `lib/constants/feature_style.dart`.

| Fitur | Gambar | Warna |
|---|---|---|
| SimbolKu | dua kartu | ungu |
| IsyaratKu | telapak tangan | toska |
| CaptionKu | mikrofon dan balon teks | oranye |
| EkspresiKu | megafon | biru |
| IngatKu | apel di balon pikiran | hijau |
| JadwalKu | jam weker | kuning |

Komponen bersama ada di `lib/widgets/`. Layar baru sebaiknya memakai ini, bukan membuat sendiri:

| Komponen | Guna |
|---|---|
| `TemanAppBar`, `TemanNavBar` | judul layar dan menu bawah |
| `TemanMaskot` | maskot hidup yang mengobrol |
| `SpeechBubble` | balon bicara |
| `TemanLoading`, `TemanDots` | layar tunggu dengan balon melompat; tiga titik untuk tombol |
| `TemanMessage` | layar kosong (maskot tidur) atau gagal (maskot cemas), dengan pesan dan tombol |
| `StickerBox`, `PictureTile` | kartu dengan alas tebal, kotak gambar |
| `InfoSection` | bagian di halaman info |
| `TemanProgressBar` | kemajuan belajar dan kuis |

Warna tidak ditulis langsung di layar; ambil dari `context.colors`, `AppColors`, atau `FeatureStyle`. Tulisan di atas warna fitur selalu `AppColors.ink`, karena warna fitur tetap cerah di mode gelap. `test/app/look_test.dart` gagal bila warna lama InkuSense muncul lagi.

## 7. Animasi

| Animasi | Di mana | Kapan |
|---|---|---|
| Dua balon maskot membal masuk lalu mengobrol bergantian | Beranda, masuk, hasil kuis, CaptionKu, EkspresiKu, alarm | saat muncul dan saat maskotnya diketuk; terus-menerus saat memuat, membacakan, atau alarm |
| `TemanLoading`: kedua balon melompat bergantian | saat memuat | selama menunggu |
| `PopIn`: isi layar muncul berurutan | saat layar dibuka | sekali |
| `Bouncy`: memantul saat ditekan | kartu dan tombol | setiap ketukan |
| `ConfettiBurst` | jawaban kuis benar, skor 70 ke atas | sekali |
| Skor menghitung naik | hasil kuis | sekali |
| Jam weker bergoyang | layar alarm | sampai dimatikan |

Semua animasi berhenti bila "Hapus animasi" dinyalakan di pengaturan aksesibilitas HP, karena sebagian anak terganggu oleh gerakan.

## 8. Suara

**Efek suara.** Hanya berbunyi sebagai jawaban atas sentuhan, tidak pernah sendiri, karena sebagian anak mudah kaget. Volumenya pelan dan bisa dimatikan di Profil, Tampilan & Suara. Suaranya dibuat sendiri oleh `tool/suara/buat_suara.py`, jadi tidak ada lisensi pihak lain.

| Bunyi | Kapan |
|---|---|
| `ketuk`: gelembung pecah | menu, tombol, dan kartu kata |
| `obrol`: dua balon mengobrol | maskot disentuh |
| `benar`: dua nada naik | jawaban kuis benar |
| `salah`: dua nada turun pelan | jawaban kuis belum tepat |
| `hore`: nada naik panjang | kuis selesai |

Ungkapan cepat di SimbolKu tidak memakai efek suara, karena langsung diucapkan.

**Suara yang berbicara di SimbolKu.** Memakai mesin suara HP dengan nada 1,3 (biasa 1,0) dan kecepatan 0,53 (biasa 0,5) supaya terdengar ceria tetapi tetap jelas. Dari suara Indonesia yang terpasang, yang dipilih adalah yang tidak butuh internet, lalu yang perempuan. Android tidak memberi tahu jenis suara, jadi dikenali dari namanya: suara Google memakai [daftar Readium](https://github.com/readium/speech/blob/main/json/id.json), suara Samsung memakai akhiran `SMTf` (dugaan, belum dicek di HP Samsung). Kalau di HP hanya ada suara laki-laki, suara itulah yang dipakai.

## 9. Tahap pengerjaan

**Tahap 1: SimbolKu**
1. Logo, 6 kartu contoh, palet, huruf, dan tampilan SimbolKu.
2. Gaya 6 kartu contoh disetujui.
3. Tiga puluh kartu sisanya. Selesai 2027-01-01.

**Tahap 2: layar lain**
1. Warna dan huruf dipindahkan ke tema aplikasi, lalu diterapkan ke semua layar. Selesai di kode 2027-01-01.
2. Ikon aplikasi, ikon menu Home, splash, dan gambar onboarding. Selesai untuk Android 2027-01-01.

**Tahap 3: mode gelap dan suara**
1. Mode terang, gelap, dan ikuti HP. Selesai di kode 2027-01-01.
2. Efek suara, animasi loading, dan suara SimbolKu yang ceria. Selesai di kode 2027-01-01.
