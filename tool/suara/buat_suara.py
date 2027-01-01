#!/usr/bin/env python3
"""Membuat efek suara Teman Bicara ke assets/audio/efek/.

Semuanya dihitung di sini (tanpa rekaman dan tanpa paket tambahan), jadi tidak
ada lisensi pihak lain. Jalankan dari folder mana saja:

    python3 tool/suara/buat_suara.py

Volumenya sengaja pelan dan awal-akhirnya halus, supaya anak tidak kaget.
"""
import math
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parents[2] / 'assets/audio/efek'


def nada(durasi, dari, ke=None, *, turun=6.0, warna=((1, 1.0),), getar=0.0):
    """Satu nada yang meluncur [dari]->[ke] Hz lalu memudar.

    warna: (kelipatan frekuensi, kuat) tiap harmonik. getar: kuat vibrato.
    """
    ke = ke or dari
    n = int(durasi * RATE)
    total = sum(kuat for _, kuat in warna)
    fase, hasil = 0.0, []
    for i in range(n):
        t = i / n
        hz = dari * (ke / dari) ** t
        hz *= 1 + getar * math.sin(2 * math.pi * 22 * i / RATE)
        fase += 2 * math.pi * hz / RATE
        masuk = min(1.0, i / (0.004 * RATE))
        keluar = min(1.0, (n - i) / (0.012 * RATE))
        besar = math.exp(-turun * t) * masuk * keluar
        # Harmonik di atas batas rekaman akan berubah jadi nada sumbang.
        hasil.append(besar / total * sum(
            k * math.sin(m * fase) for m, k in warna if m * hz < RATE / 2))
    return hasil


def susun(*bagian):
    """Menumpuk (mulai detik, kuat, nada)."""
    panjang = max(int(mulai * RATE) + len(isi) for mulai, _, isi in bagian)
    hasil = [0.0] * panjang
    for mulai, kuat, isi in bagian:
        awal = int(mulai * RATE)
        for i, x in enumerate(isi):
            hasil[awal + i] += kuat * x
    return hasil


def simpan(nama, isi, puncak):
    terbesar = max(abs(x) for x in isi)
    data = b''.join(
        struct.pack('<h', round(x / terbesar * puncak * 32767)) for x in isi)
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f'{nama}.wav'), 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(data)
    print(f'{nama}.wav  {len(isi) / RATE:.2f} dtk  {len(data) // 1024} KB')


MARIMBA = ((1, 1.0), (4, 0.22), (10, 0.05))
BALON = ((1, 1.0), (2, 0.45), (3, 0.18))
C5, E5, G5, C6, E6 = 523.25, 659.25, 783.99, 1046.5, 1318.5

# Gelembung pecah: kartu, menu, dan tombol.
simpan('ketuk', nada(0.09, 380, 980, turun=4.5), 0.34)

# Dua balon mengobrol: yang besar dulu, lalu yang kecil menjawab.
simpan('obrol', susun(
    (0.00, 1.0, nada(0.11, 430, 560, turun=2.5, warna=BALON, getar=0.02)),
    (0.12, 1.0, nada(0.10, 520, 470, turun=2.5, warna=BALON, getar=0.02)),
    (0.30, 0.9, nada(0.09, 760, 980, turun=2.5, warna=BALON, getar=0.03)),
    (0.40, 0.9, nada(0.13, 900, 1180, turun=3.0, warna=BALON, getar=0.03)),
), 0.34)

# Jawaban benar.
simpan('benar', susun(
    (0.00, 0.9, nada(0.35, E5, warna=MARIMBA)),
    (0.11, 1.0, nada(0.50, C6, warna=MARIMBA)),
), 0.45)

# Belum tepat: turun pelan, seperti "wah, hampir".
simpan('salah', susun(
    (0.00, 1.0, nada(0.20, 392, 349, turun=2.5, warna=BALON)),
    (0.19, 1.0, nada(0.32, 330, 262, turun=3.0, warna=BALON, getar=0.01)),
), 0.28)

# Kuis selesai.
simpan('hore', susun(
    (0.00, 0.8, nada(0.35, C5, warna=MARIMBA)),
    (0.10, 0.8, nada(0.35, E5, warna=MARIMBA)),
    (0.20, 0.9, nada(0.35, G5, warna=MARIMBA)),
    (0.32, 1.0, nada(0.80, C6, turun=4.5, warna=MARIMBA)),
    (0.32, 0.5, nada(0.80, E5, turun=4.5, warna=MARIMBA)),
    (0.50, 0.35, nada(0.30, E6, warna=MARIMBA)),
    (0.62, 0.30, nada(0.45, C6 * 2, warna=MARIMBA)),
), 0.45)
