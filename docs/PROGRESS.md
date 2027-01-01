# Progress Teman Bicara

Terakhir diperbarui: 2027-01-01. Rincian desain ada di `DESAIN_TEMAN_BICARA.md`, catatan teknis di `DEVELOPMENT_LOG.md`.

**Posisi sekarang:** semua layar sudah memakai gaya baru di kode (Tahap 2). Berikutnya: dicoba di HP, lalu 30 gambar kartu sisanya.

## Tahap 1: SimbolKu

- [x] Palet baru: ungu, kuning, krem
- [x] Logo dua balon bicara
- [x] 6 kartu contoh: saya, makan, minum, toilet, senang, tolong
- [x] Warna kartu mengikuti contoh Bu Qori: biru, hijau, oranye, toska
- [x] Huruf Nunito
- [x] Tampilan baru SimbolKu
- [ ] Gaya kartu contoh disetujui
- [ ] 30 kartu sisanya
- [ ] Dicoba di HP

## Tahap 2: layar lain

- [x] Warna, huruf, dan bentuk baru di semua layar
- [x] Ikon aplikasi di HP Android
- [x] Gambar fitur di Beranda
- [x] Splash dan gambar perkenalan
- [x] Maskot dan animasi
- [ ] Dicoba di HP
- [ ] Ikon aplikasi di iOS dan web

![Tampilan semua layar](images/tampilan_semua_layar.png)

## Kartu bergambar: 6 dari 36

| Kelompok | Sudah | Belum |
|---|---|---|
| Pembuka | saya | mau, merasa |
| Kebutuhan dan kegiatan | makan, minum, toilet | mandi, bermain, tidur, lapar, pipis, BAB, cuci tangan, sikat gigi, ganti baju, istirahat, bangun, berpakaian, sarapan, ke sekolah, belajar, pulang |
| Perasaan | senang | sedih, sakit, marah, takut, bingung, capek, bosan, tenang |
| Sosial | tolong | selesai |
| Ungkapan cepat | – | Saya ingin ditemani, Saya butuh istirahat, Tolong bantu saya |

## Perintah commit

Jalankan dari folder utama proyek, berurutan dari nomor 1. Beri tanda centang setelah di-commit.

### Tahap 1, bagian 1 (2026-12-31): sudah di-commit dan di-push

- [x] **1. Logo dan gambar kartu**

```bash
git add tool/gambar assets/images/kartu assets/images/logo_teman_bicara.png
git commit -m "feat: tambah logo Teman Bicara dan 6 gambar kartu"
```

- [x] **2. Huruf Nunito**

```bash
git add assets/fonts pubspec.yaml lib/screens/credits_screen.dart
git commit -m "feat: tambah font Nunito dan daftarkan gambar kartu"
```

- [x] **3. Tampilan baru SimbolKu**

```bash
git add lib/constants lib/pages/simbolku_page.dart lib/utils/card_images.dart lib/widgets test
git commit -m "feat: tampilan baru SimbolKu dengan warna dan gambar Teman Bicara"
```

- [x] **4. Dokumentasi**

```bash
git add docs
git commit -m "docs: tambah desain dan progress Teman Bicara"
```

### Perbaikan `flutter run` (2026-12-31): sudah di-commit

- [x] **5. Abaikan cache Gradle**

```bash
git add .gitignore
git commit -m "chore: abaikan folder cache .gradle"
```

- [x] **6. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat perbaikan build Gradle"
```

### Tahap 2: semua layar (2027-01-01)

Urutannya penting: nomor 14 mengambil sisa `lib/screens` yang belum masuk nomor 10, 11, dan 13. Aplikasi baru lengkap setelah nomor 14.

- [ ] **7. Gambar fitur, maskot, dan perkenalan**

```bash
git add tool/gambar assets/images pubspec.yaml
git commit -m "feat: tambah gambar fitur, maskot, dan perkenalan"
```

- [ ] **8. Ikon aplikasi Android**

```bash
git add android/app/src/main/res
git commit -m "feat: ganti ikon aplikasi dan layar buka Android"
```

- [ ] **9. Tema dan komponen bersama**

```bash
git add lib/constants lib/widgets lib/main.dart
git commit -m "feat: tambah tema, maskot, balon bicara, dan animasi"
```

- [ ] **10. Layar awal dan Beranda**

```bash
git add lib/screens/splash_screen.dart lib/screens/onboarding_screen.dart lib/screens/auth lib/screens/child_gate_screen.dart lib/screens/welcome_profile_screen.dart lib/screens/pilih_anak_screen.dart lib/screens/home_screen.dart
git commit -m "feat: tampilan baru layar awal, masuk, dan Beranda"
```

- [ ] **11. SimbolKu, IsyaratKu, EkspresiKu, CaptionKu**

```bash
git add lib/pages lib/features/isyaratku lib/screens/ekspresiku_screen.dart lib/screens/captionku_screen.dart
git commit -m "feat: tampilan baru fitur komunikasi"
```

- [ ] **12. IngatKu**

```bash
git add lib/features/ingatku
git commit -m "feat: tampilan baru IngatKu dan perbaiki main lagi di kuis"
```

- [ ] **13. JadwalKu dan layar alarm**

```bash
git add lib/screens/jadwalku_screen.dart lib/screens/alarm_ring_screen.dart
git commit -m "feat: tampilan baru JadwalKu dan layar alarm"
```

- [ ] **14. Riwayat, BantuanKu, Profil, dan halaman info**

```bash
git add lib/screens
git commit -m "feat: tampilan baru Riwayat, BantuanKu, Profil, dan halaman info"
```

- [ ] **15. Test**

```bash
git add test
git commit -m "test: uji semua layar, kuis, dan komponen baru"
```

- [ ] **16. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat tampilan baru semua layar"
```
