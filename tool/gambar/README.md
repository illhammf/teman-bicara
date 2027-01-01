# Gambar Teman Bicara

Semua gambar kartu, fitur, maskot, dan logo digambar sendiri untuk aplikasi ini, tidak diambil dari internet.

| File | Isi |
|---|---|
| `palet.mjs` | Warna dan tebal garis |
| `tokoh.mjs` | Tokoh anak: kepala, mata, mulut, badan, tangan |
| `kartu.mjs` | Satu gambar per kartu; namanya sama dengan label kartu |
| `logo.mjs` | Logo dan maskot dua balon bicara |
| `fitur.mjs` | Gambar enam fitur, Belajar, dan Latihan |
| `adegan.mjs` | Tiga gambar perkenalan |
| `buat.mjs` | Membuat SVG dan PNG |
| `svg/` | Hasil SVG, bisa dibuka di Figma atau Inkscape |

## Membuat ulang semua gambar

Perlu Node.js.

```bash
cd tool/gambar
npm install
npm run buat
```

PNG masuk ke `assets/images/` (`kartu/`, `fitur/`, `maskot/`, `perkenalan/`, dan logo) serta ikon aplikasi di `android/app/src/main/res/`. Jangan mengedit file di `svg/` langsung karena akan tertimpa; ubah file `.mjs`-nya.

## Menambah gambar kartu

1. Tambah gambarnya di `kartu.mjs`.
2. Jalankan `npm run buat`.
3. Tambah labelnya di `lib/utils/card_images.dart`.
