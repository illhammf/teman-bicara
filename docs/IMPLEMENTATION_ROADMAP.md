# InkuSense — Roadmap Implementasi

Terakhir diperbarui: 2027-01-01. Status: NOT STARTED, IN PROGRESS, BLOCKED, COMPLETED.

| Tahap | Nama | Prioritas | Bergantung pada | Status |
|---|---|---|---|---|
| 00 | Audit & dokumentasi | P0 | — | COMPLETED |
| 01 | Konfigurasi backend termuat | P0 | project Supabase (dari pemilik proyek) untuk verifikasi login | BLOCKED (kode selesai) |
| 02 | Keamanan & sesi autentikasi | P0 | 01; dashboard Supabase untuk verifikasi | BLOCKED (kode selesai) |
| 03 | Skema database & RLS | P0 | 01 + akses dashboard Supabase | IN PROGRESS (03C-1, 03C-1b, dan 03C-2 selesai: 10 migration dan seed di Mumbai dan Singapore, uji 176/176 lulus di keduanya; 03C-4a selesai di kode: profil anak dan riwayat per anak, 149 test lulus; 03C-4b selesai di kode: papan bicara SimbolKu; keduanya belum diuji di perangkat) |
| 04 | Baseline test | P1 | — | NOT STARTED |
| 05 | Stabilisasi bug jadwal & riwayat | P1 | 04; 03 untuk riwayat | Selesai di kode (2027-01-01); alarm sudah dicoba sebagian di HP |
| 06 | Papan komunikasi visual 3×3 | P1 | 04 | IN PROGRESS (grid 3 kolom, warna, dan kalimat di SimbolKu selesai lewat 03C-4b; sisanya di bagian 06) |
| 07 | Offline-first | P1 | 03, 06 | NOT STARTED |
| 08 | Caregiver/operator & pengelolaan konten | P1 | 02, 03, 06 | NOT STARTED |
| 09 | Rekomendasi AI (opsional) | P3 | 08 + data & persetujuan | NOT STARTED |
| 10 | Kesiapan penelitian | P2 | 03, 05 | NOT STARTED |
| 11 | Rilis Play Store | P2 | 02, 05, 07 | NOT STARTED |

Catatan 2027-01-01: gaya Teman Bicara sudah diterapkan ke semua layar, termasuk ikon aplikasi Android. Ke-36 kartu sudah bergambar, dan ada mode gelap, efek suara, serta perbaikan kamera IsyaratKu. Semuanya belum diuji di HP.

Catatan 2026-12-31 (Bu Qori): tampilan baru dikerjakan dalam dua tahap, SimbolKu lebih dulu. Status terbarunya di `PROGRESS.md`, desainnya di `DESAIN_TEMAN_BICARA.md`.

Catatan 2026-12-21 (Bu Qori): nama tampilan menjadi "Teman Bicara" (selesai di kode; ikon dan logo baru belum ada, M-24). Warna diminta "jangan sama": kelima warna kartu SimbolKu sudah dibuat berbeda jelas (03C-4b); warna utama aplikasi di layar lain belum diubah.

Catatan 2026-12-10: nomor 02 dan 03 ditukar mengikuti urutan pemilik proyek (autentikasi lebih dulu, lalu database).

## Acceptance criteria

### 00 — Audit & dokumentasi
- [x] Lima dokumen di `docs/` tersedia tanpa secret.
- [x] `flutter analyze` dijalankan dan dicatat.
- [x] Source code aplikasi tidak diubah.

### 01 — Konfigurasi backend (C-01)
- [x] `.env` terdaftar sebagai asset dan terbaca (diuji dengan test dan isi APK).
- [x] `.env.example` tanpa nilai tersedia; `.env` tetap di luar Git.
- [x] Aplikasi dapat dibangun tanpa kredensial asli; tanpa crash saat backend tidak tersedia (test).
- [x] Secret/`service_role` key ditolak; petunjuk konfigurasi di `README.md`.
- [x] Supabase terinisialisasi di perangkat Android dengan konfigurasi asli — dilaporkan pemilik proyek, tidak diverifikasi langsung.
- [ ] Register, login, restart, logout di perangkat — dipindahkan ke Tahap 02.

### 02 — Keamanan & sesi autentikasi (C-02)
- [x] Password tidak disimpan; nilai lama dihapus (test).
- [x] Sesi dipulihkan setelah aplikasi dibuka ulang; logout mengakhiri sesi, termasuk saat offline (test).
- [x] Validasi form, pesan error ramah, dan pencegahan submit ganda (test).
- [x] Google Sign-In dan mode tamu diaudit; konfigurasi yang kurang dicatat.
- [ ] Register, login, restart, logout di perangkat Android dengan project asli — NEEDS USER ACTION.
- [ ] Reset password dan verifikasi email berfungsi (M-08, belum dikerjakan).
- [ ] Data lokal dipisah per akun atau dibersihkan saat logout (M-06, belum dikerjakan).

### 03 — Database & RLS (H-01, H-05)
- [x] 03A: desain, ERD, RLS, dan rencana di `DATABASE_*.md`.
- [x] Keputusan desain 1–7 disetujui (2026-12-10).
- [x] 03B: query inspeksi read-only dan panduan (`docs/sql/`); validasi desain V-01–V-26.
- [x] Inspeksi read-only Q01–Q25 (2026-12-19): database kosong.
- [x] Koreksi validasi disetujui; jadwal masuk v1; desain kartu dari mockup.
- [x] Keputusan desain kartu (`DATABASE_DESIGN.md` 14.6) dan pembuka per kartu (2026-12-19).
- [x] Izin memulai 03C-1 di database uji (2026-12-19).
- [x] Kondisi database aplikasi diperiksa (Q01–Q25, 2026-12-19).
- [x] Migration v1, seed, dan uji RLS ditulis di `supabase/` (2026-12-19).
- [x] Migration dan seed diterapkan dan diuji di database uji `kmjxxwxkfptksjvnqtjm` (2026-12-19): uji kering dalam satu transaksi yang dibatalkan, lalu penerapan lewat MCP `apply_migration`.
- [x] Di project uji: RLS aktif di 16 tabel; skenario 1–11, 13–20 membuktikan akun tidak bisa membaca/mengubah data satu sama lain (165/165 lulus).
- [x] 03C-1b: tiga celah dari review diperbaiki lewat migration ke-10; uji baru gagal tanpa perbaikan dan lulus dengan perbaikan (176/176) (2026-12-19).
- [x] Supabase CLI 3.7.0, `supabase/config.jsonc`, dan `supabase/.gitignore` disiapkan; perintah 03C-2 ditulis di `supabase/README.md` (belum dijalankan).
- [x] 03C-2: 10 migration dan seed diterapkan ke project Singapore `xiuxpanpxzmzljlggmeh` lewat Supabase CLI; uji RLS 176/176; Security Advisor sama dengan Mumbai (2026-12-19, dilaporkan pemilik project, tidak diverifikasi langsung oleh AI).
- [ ] Storage `child-media` diuji (skenario 12, v2): BELUM DIUJI.
- [ ] Hapus akun transaksional di server: bagian database (trigger `purge_owned_children`) lulus di project uji; Edge Function `delete-account` (03C-5) BELUM DIUJI.
- [x] Security Advisor dicek; hasil Singapore sama dengan Mumbai. M-19 ditutup (2026-12-19, dilaporkan pemilik project, tidak diverifikasi langsung oleh AI).
- [ ] Hak `service_role` untuk Edge Function diputuskan di 03C-5 (`KNOWN_ISSUES.md` M-20).
- [x] 03C-4a (kode): profil anak (buat lewat RPC, pilih, anak aktif per akun, "Nanti saja" diingat), gerbang setelah login yang tidak mengunci pengguna, riwayat ke `communication_events`/`quiz_attempts`, tanpa tabel `riwayat_*`, tanpa batas 50, `profiles` tanpa email/insert, hapus akun jujur "belum tersedia". `flutter analyze` tanpa error/warning, `flutter test` 149/149 (2026-12-19).
- [ ] 03C-4a diuji di HP terhadap project Singapore (langkah di `DEVELOPMENT_LOG.md`, `KNOWN_ISSUES.md` M-22) — NEEDS USER ACTION.
- [x] 03C-4b (kode): SimbolKu membaca skema baru dengan cache seluruh papan, grid 3 kolom, warna per peran, kalimat dengan pembuka, dan pesan bila suara gagal (M-21) (2026-12-21).
- [ ] 03C-4b diuji di HP (langkah di `DEVELOPMENT_LOG.md`, `KNOWN_ISSUES.md` M-26) — NEEDS USER ACTION.
- [ ] Sisa 03C-4: jadwal ke `schedules`.

### 04 — Baseline test (H-08)
- [ ] `flutter test` berjalan.
- [x] Unit test untuk ID alarm dan jadwal berulang (`test/jadwalku/`, 2027-01-01).
- [ ] Unit test untuk mapping model.

### 05 — Stabilisasi (H-02, H-03, H-04, M-02 – M-05, M-07)
- [x] Jadwal massal dapat dihapus dan layar alarm muncul (H-03, 2027-01-01; layar alarm terbukti muncul di HP).
- [x] Alarm harian/mingguan dipasang untuk periode berikutnya (H-04, 2027-01-01).
- [x] "Hari ini saja" tersimpan dan alarm hari itu dilewati (M-02, 2027-01-01).
- [ ] Alarm diuji di HP (langkah di `DEVELOPMENT_LOG.md`, `KNOWN_ISSUES.md` M-30) — NEEDS USER ACTION.
- [x] Kegagalan simpan riwayat menampilkan pesan gagal dengan alasannya (H-02, dikerjakan di 03C-4a; belum diuji di perangkat).
- [x] IsyaratKu: model SIBI/BISINDO ikut ter-bundle, gagal muat tampil di layar, dan ganti mode cepat aman (M-23, 2026-12-19; belum diuji di perangkat).

### 06 — Papan komunikasi (M-01, M-11)
- [x] SimbolKu: grid 3 kolom, 9 kartu terlihat, scroll vertikal, di minimal dua ukuran layar (test 360×800 dan 412×915; 03C-4b).
- [ ] Kartu bergambar jelas, berjarak, berlabel Bahasa Indonesia, bersuara saat disentuh (label dan jarak selesai; ke-36 kartu sudah bergambar; kartu kata berbunyi kecil saat disentuh, tetapi belum mengucapkan katanya).
- [ ] Label dapat dibaca TalkBack (semantik kartu dan tab sudah diuji lewat test; TalkBack di HP belum).

### 07 — Offline-first (H-06)
- [ ] Papan komunikasi dan suara berfungsi tanpa jaringan sejak instalasi pertama (konten bawaan).
- [ ] Tidak ada crash bila backend tidak tersedia.

### 08 — Caregiver/operator (H-07)
- [ ] Peran dan relasi caregiver–anak ditegakkan oleh RLS.
- [ ] Tambah/ubah/sembunyikan kartu dan gambar per anak.

### 09 — AI opsional
- [ ] Hanya menyarankan; caregiver memutuskan; dapat dimatikan; aplikasi tetap penuh tanpa AI.

### 10 — Penelitian (M-03, M-05, M-09)
- [ ] Persetujuan orang tua/wali dan kebutuhan etik dikonfirmasi dengan dosen.
- [ ] Data tidak terhapus otomatis; ekspor anonim tersedia.
- [ ] Akurasi model isyarat diukur dengan metodologi tertulis.

### 11 — Play Store (H-09, M-10)
- [ ] targetSdk memenuhi syarat terbaru; izin alarm dijustifikasi.
- [ ] AAB release bertanda tangan dan diuji di perangkat.
- [ ] Kebijakan privasi akurat dan tersedia online; kebijakan keluarga/anak dipenuhi.
