# Desain Tampilan Teman Bicara

Ditulis: 2026-12-31, diperbarui 2027-01-01. Status: disetujui 2026-12-31. Kemajuan pengerjaan ada di `PROGRESS.md`.

## 1. Tujuan

Bu Qori meminta aplikasi tidak terlihat seperti InkuSense: nama, warna, logo, dan gambar baru. Yang didahulukan adalah papan simbol, dengan gambar kartu buatan sendiri mengikuti mockup di `tampilan_rancangan/`.

Tidak termasuk: bilah bawah dan tombol "Pengasuh" di mockup, karena keduanya mengubah alur aplikasi, bukan hanya tampilan. Logika alarm (JadwalKu) dan deteksi isyarat (IsyaratKu) tidak disentuh. Database tidak diubah.

## 2. Pilihan yang dipertimbangkan

| Cara membuat gambar | Kelebihan | Kekurangan |
|---|---|---|
| **A. Digambar sendiri lewat kode SVG (dipilih)** | Tokoh selalu sama, bebas hak cipta, bisa diedit, tampil tanpa internet | Lebih sederhana daripada mockup |
| B. Dibuat dengan AI | Lebih mirip mockup | Tokoh sulit dibuat sama di 36 kartu |

## 3. Warna

Semua ada di `lib/constants/app_colors.dart`, kecuali warna kartu di `lib/constants/card_role_colors.dart`.

| Kegunaan | Warna | Kontras |
|---|---|---|
| Tombol utama, tab terpilih, judul | ungu `#6C4CE0`, teks putih | 5,6:1 |
| Tombol kedua, hiasan | kuning `#FFC83D`, teks `#2A2238` | 9,8:1 |
| Latar | krem `#FFF8EC`, teks `#2A2238` | 14,4:1 |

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
- Urutan yang tampil di kartu: gambar dari server (`image_path`), gambar bawaan aplikasi, lalu ikon.

| Kartu | Gambar | | Kartu | Gambar |
|---|---|---|---|---|
| saya ✅ | anak menunjuk dirinya | | belajar | buku terbuka dan pensil |
| mau | telapak tangan menengadah | | pulang | anak menuju rumah |
| merasa | anak dan balon pikiran berisi hati | | senang ✅ | tertawa, kedua tangan naik |
| makan ✅ | mangkuk nasi dan lauk | | sedih | air mata |
| minum ✅ | gelas air dengan sedotan | | marah | alis turun, kepalan tangan |
| toilet ✅ | kloset | | takut | tangan di depan mulut |
| mandi | pancuran air | | bingung | tangan di dagu, tanda tanya |
| bermain | bola dan balok | | capek | menguap |
| tidur | tempat tidur, "zzz" | | bosan | dagu bertumpu di tangan |
| lapar | anak memegang perut | | sakit | tangan di dahi |
| pipis | anak dan balon berisi kloset | | tenang | mata terpejam, tersenyum |
| BAB | anak duduk di kloset | | tolong ✅ | tangan terulur |
| cuci tangan | dua tangan di bawah keran | | selesai | dua bendera kotak-kotak |
| sikat gigi | sikat dan gigi tersenyum | | Saya ingin ditemani | dua anak berdampingan |
| ganti baju | kaus dan panah berputar | | Saya butuh istirahat | anak berbaring di bantal |
| istirahat | anak bersandar | | Tolong bantu saya | dua tangan bertemu |
| bangun | anak meregangkan badan di kasur | | berpakaian | kaus dan celana |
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
| `TemanMessage` | layar kosong (maskot tidur) atau gagal (maskot cemas), dengan pesan dan tombol |
| `StickerBox`, `PictureTile` | kartu dengan alas tebal, kotak gambar |
| `InfoSection` | bagian di halaman info |
| `TemanProgressBar` | kemajuan belajar dan kuis |

Warna tidak ditulis langsung di layar; ambil dari `AppColors` atau `FeatureStyle`. `test/app/look_test.dart` gagal bila warna lama InkuSense muncul lagi.

## 7. Animasi

| Animasi | Di mana | Kapan |
|---|---|---|
| Dua balon maskot membal masuk lalu mengobrol bergantian | Beranda, masuk, hasil kuis, CaptionKu, EkspresiKu, alarm | saat muncul dan saat maskotnya diketuk; terus-menerus saat memuat, membacakan, atau alarm |
| `PopIn`: isi layar muncul berurutan | saat layar dibuka | sekali |
| `Bouncy`: memantul saat ditekan | kartu dan tombol | setiap ketukan |
| `ConfettiBurst` | jawaban kuis benar, skor 70 ke atas | sekali |
| Skor menghitung naik | hasil kuis | sekali |
| Jam weker bergoyang | layar alarm | sampai dimatikan |

Semua animasi berhenti bila "Hapus animasi" dinyalakan di pengaturan aksesibilitas HP, karena sebagian anak terganggu oleh gerakan.

## 8. Tahap pengerjaan

**Tahap 1: SimbolKu**
1. Logo, 6 kartu contoh, palet, huruf, dan tampilan SimbolKu.
2. Gaya 6 kartu contoh disetujui.
3. Tiga puluh kartu sisanya.

**Tahap 2: layar lain**
1. Warna dan huruf dipindahkan ke tema aplikasi, lalu diterapkan ke semua layar. Selesai di kode 2027-01-01.
2. Ikon aplikasi, ikon menu Home, splash, dan gambar onboarding. Selesai untuk Android 2027-01-01.
