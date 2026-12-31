# Progress Teman Bicara

Terakhir diperbarui: 2026-12-31. Rincian desain ada di `DESAIN_TEMAN_BICARA.md`, catatan teknis di `DEVELOPMENT_LOG.md`.

**Posisi sekarang:** Tahap 1, menunggu persetujuan gaya 6 kartu contoh.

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

- [ ] Warna dan huruf baru di semua layar
- [ ] Ikon aplikasi di HP
- [ ] Ikon menu Home
- [ ] Splash dan gambar onboarding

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

### Perbaikan `flutter run` (2026-12-31)

- [ ] **5. Abaikan cache Gradle**

```bash
git add .gitignore
git commit -m "chore: abaikan folder cache .gradle"
```

- [ ] **6. Dokumentasi**

```bash
git add docs
git commit -m "docs: catat perbaikan build Gradle"
```
