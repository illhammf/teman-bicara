# Progress Teman Bicara

Terakhir diperbarui: 2027-01-01. Rincian desain ada di `DESAIN_TEMAN_BICARA.md`, catatan teknis di `DEVELOPMENT_LOG.md`.

**Posisi sekarang:** menu hapus JadwalKu dan perbaikan CaptionKu selesai di kode (Tahap 5). Berikutnya: coba di HP, lalu putuskan dua hal di akhir Tahap 5. Langkah ujinya ada di catatan terakhir `DEVELOPMENT_LOG.md`.

## Tahap 1: SimbolKu

- [x] Palet baru: ungu, kuning, krem
- [x] Logo dua balon bicara
- [x] 6 kartu contoh: saya, makan, minum, toilet, senang, tolong
- [x] Warna kartu mengikuti contoh Bu Qori: biru, hijau, oranye, toska
- [x] Huruf Nunito
- [x] Tampilan baru SimbolKu
- [x] Gaya kartu contoh disetujui
- [x] 30 kartu sisanya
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

## Tahap 3: gambar lengkap, mode gelap, dan suara

- [x] 30 gambar kartu sisanya, jadi 36 dari 36
- [x] Mode terang, gelap, dan ikuti HP (Profil, Tampilan & Suara)
- [x] Kamera IsyaratKu tidak gepeng lagi dan selebar layar
- [x] Animasi loading: dua balon melompat bergantian
- [x] Efek suara, bisa dimatikan di Profil
- [x] Suara SimbolKu: perempuan, lebih ceria
- [ ] Dicoba di HP: kamera, efek suara, dan suara SimbolKu

![Semua kartu](images/semua_kartu.png)

![Mode gelap](images/tampilan_mode_gelap.png)

## Tahap 4: alarm JadwalKu dan bug lain

- [x] Jadwal massal bisa dihapus beserta alarmnya, dan layar alarmnya muncul (H-03)
- [x] Alarm harian dan mingguan berbunyi lagi di hari berikutnya (H-04)
- [x] "Hari ini saja" tersimpan (M-02)
- [x] EkspresiKu dan IsyaratKu memakai suara ceria yang sama (L-14)
- [x] Kontak pendamping yang gagal dimuat diberi tahu (M-04)
- [x] `flutter analyze` bersih (L-07)
- [x] Project Supabase diaktifkan lagi lewat dashboard (M-28)
- [x] Alarm dicoba di HP: berbunyi dan layarnya muncul, juga saat layar HP mati (M-30)
- [ ] Alarm dicoba setelah HP dinyalakan ulang, dan jadwal berulang di hari berikutnya

## Tahap 5: menu hapus JadwalKu dan CaptionKu

- [x] Hapus satu jadwal lewat tombol tempat sampah di kartunya, bisa diurungkan
- [x] Hapus sekaligus: yang sudah lewat, atau semua jadwal
- [x] Jadwal yang sudah lewat diberi tanda "Sudah lewat"
- [x] Jadwal tampil urut jam, dan rekaman suaranya ikut terhapus (L-15)
- [x] CaptionKu terus mendengar setelah satu kalimat, dan ucapan lama tidak hilang (M-31)
- [x] CaptionKu memberi satu baris kosong setelah jeda 3 detik atau lebih
- [x] Ikon notifikasi alarm: dua balon bicara, bukan kotak abu-abu (L-16)
- [x] Tulisan di semua dialog lebih besar dan terbaca di mode gelap (L-18)
- [ ] Dicoba di HP
- [ ] Keputusan: huruf IsyaratKu lebih mudah terbaca (M-32)
- [ ] Keputusan: sumber suara yang lebih bagus (M-33)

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

### Tahap 2: semua layar (2027-01-01): sudah di-commit

Urutannya penting: nomor 14 mengambil sisa `lib/screens` yang belum masuk nomor 10, 11, dan 13. Aplikasi baru lengkap setelah nomor 14.

- [x] **7. Gambar fitur, maskot, dan perkenalan**

```bash
git add tool/gambar assets/images pubspec.yaml
git commit -m "feat: tambah gambar fitur, maskot, dan perkenalan"
```

- [x] **8. Ikon aplikasi Android**

```bash
git add android/app/src/main/res
git commit -m "feat: ganti ikon aplikasi dan layar buka Android"
```

- [x] **9. Tema dan komponen bersama**

```bash
git add lib/constants lib/widgets lib/main.dart
git commit -m "feat: tambah tema, maskot, balon bicara, dan animasi"
```

- [x] **10. Layar awal dan Beranda**

```bash
git add lib/screens/splash_screen.dart lib/screens/onboarding_screen.dart lib/screens/auth lib/screens/child_gate_screen.dart lib/screens/welcome_profile_screen.dart lib/screens/pilih_anak_screen.dart lib/screens/home_screen.dart
git commit -m "feat: tampilan baru layar awal, masuk, dan Beranda"
```

- [x] **11. SimbolKu, IsyaratKu, EkspresiKu, CaptionKu**

```bash
git add lib/pages lib/features/isyaratku lib/screens/ekspresiku_screen.dart lib/screens/captionku_screen.dart
git commit -m "feat: tampilan baru fitur komunikasi"
```

- [x] **12. IngatKu**

```bash
git add lib/features/ingatku
git commit -m "feat: tampilan baru IngatKu dan perbaiki main lagi di kuis"
```

- [x] **13. JadwalKu dan layar alarm**

```bash
git add lib/screens/jadwalku_screen.dart lib/screens/alarm_ring_screen.dart
git commit -m "feat: tampilan baru JadwalKu dan layar alarm"
```

- [x] **14. Riwayat, BantuanKu, Profil, dan halaman info**

```bash
git add lib/screens
git commit -m "feat: tampilan baru Riwayat, BantuanKu, Profil, dan halaman info"
```

- [x] **15. Test**

```bash
git add test
git commit -m "test: uji semua layar, kuis, dan komponen baru"
```

- [x] **16. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat tampilan baru semua layar"
```

### Tahap 3: gambar lengkap, mode gelap, dan suara (2027-01-01): sudah di-commit dan di-push

- [x] **17. Gambar 30 kartu sisanya**

```bash
git add tool/gambar assets/images/kartu lib/utils/card_images.dart
git commit -m "feat: lengkapi gambar untuk semua 36 kartu"
```

- [x] **18. Efek suara dan pengaturannya**

```bash
git add tool/suara assets/audio/efek pubspec.yaml lib/services/sound_fx.dart lib/services/app_settings.dart
git commit -m "feat: tambah efek suara dan pengaturan tampilan"
```

- [x] **19. Mode terang dan gelap, animasi loading**

```bash
git add lib/constants lib/widgets lib/main.dart
git commit -m "feat: tambah mode gelap, ikuti tema HP, dan animasi loading"
```

- [x] **20. Kamera IsyaratKu**

```bash
git add lib/features/isyaratku
git commit -m "fix: kamera IsyaratKu tidak gepeng dan menyala lagi setelah aplikasi dibuka ulang"
```

- [x] **21. Suara SimbolKu**

```bash
git add lib/services/board_speaker.dart lib/pages/simbolku_page.dart
git commit -m "feat: suara SimbolKu lebih ceria dan pilih suara perempuan"
```

- [x] **22. Layar lain**

```bash
git add lib/screens lib/features/ingatku
git commit -m "feat: terapkan mode gelap, loading, dan efek suara di semua layar"
```

- [x] **23. Test**

```bash
git add test
git commit -m "test: uji mode gelap, efek suara, kamera, dan pilihan suara"
```

- [x] **24. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat gambar kartu lengkap, mode gelap, dan suara"
```

### Tahap 4: alarm JadwalKu dan bug lain (2027-01-01): sudah di-commit dan di-push

- [x] **25. Suara ceria di EkspresiKu dan IsyaratKu**

```bash
git add lib/services/board_speaker.dart lib/features/isyaratku lib/screens/ekspresiku_screen.dart
git commit -m "feat: samakan suara EkspresiKu dan IsyaratKu dengan SimbolKu"
```

- [x] **26. Alarm JadwalKu**

```bash
git add lib/services/jadwal_alarm.dart lib/services/alarm_ring_listener.dart lib/services/jadwal_service.dart lib/services/notification_service.dart lib/screens/alarm_ring_screen.dart lib/screens/jadwalku_screen.dart lib/main.dart
git commit -m "fix: alarm JadwalKu berulang, bisa dihapus, dan layarnya selalu muncul"
```

- [x] **27. Kontak pendamping**

```bash
git add lib/services/profile_service.dart lib/screens/kontak_pendamping_screen.dart
git commit -m "fix: beri tahu bila kontak pendamping gagal dimuat atau disimpan"
```

- [x] **28. Bersihkan peringatan analyze**

```bash
git add lib/screens/captionku_screen.dart lib/services/supabase_service.dart .gitignore
git commit -m "chore: ganti pemanggilan lama dan abaikan file hprof"
```

- [x] **29. Test**

```bash
git add test
git commit -m "test: uji alarm JadwalKu, suara, dan kontak pendamping"
```

- [x] **30. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat perbaikan alarm JadwalKu dan langkah uji di HP"
```

### Tahap 5: menu hapus JadwalKu dan CaptionKu (2027-01-01)

Jalankan berurutan, lalu push setelah nomor 36.

- [ ] **31. CaptionKu**

```bash
git add lib/screens/captionku_screen.dart lib/utils/caption_transcript.dart
git commit -m "fix: CaptionKu terus mendengar dan memberi jarak setelah jeda panjang"
```

- [ ] **32. Menu hapus JadwalKu**

```bash
git add lib/screens/jadwalku_screen.dart lib/services/jadwal_service.dart
git commit -m "feat: hapus jadwal satu per satu atau sekaligus"
```

- [ ] **33. Ikon notifikasi alarm**

```bash
git add lib/services/jadwal_alarm.dart android/app/src/main/res
git commit -m "fix: ikon notifikasi alarm tidak lagi berupa kotak"
```

- [ ] **34. Tulisan dialog**

```bash
git add lib/constants/app_theme.dart
git commit -m "fix: tulisan di semua dialog lebih besar dan terbaca di mode gelap"
```

- [ ] **35. Test**

```bash
git add test
git commit -m "test: uji CaptionKu, menu hapus jadwal, dan ikon notifikasi"
```

- [ ] **36. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat menu hapus jadwal dan perbaikan CaptionKu"
```
