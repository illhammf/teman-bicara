// Warna yang dipakai semua gambar Teman Bicara.
export const W = {
  garis: '#2A2238',
  kulit: '#F6C197',
  kulitTua: '#E9A878',
  rambut: '#5A3A2E',
  rambutTerang: '#7A5140',
  rambutTeman: '#3D3350',
  pipi: '#FF8F7E',
  mulut: '#A8323E',
  lidah: '#FF8A8A',
  ungu: '#6C4CE0',
  unguTua: '#5638BE',
  unguMuda: '#9B83F2',
  kuning: '#FFC83D',
  kuningTua: '#F2A71B',
  putih: '#FFFFFF',
  abu: '#C9CBD8',
  abuMuda: '#E9EBF3',
  air: '#5CC4F5',
  airMuda: '#A9E2FB',
  merah: '#FF6B57',
  merahTua: '#DE4B3A',
  hijau: '#5DBB46',
  hijauTua: '#3F9A34',
  cokelat: '#C8793A',
  biru: '#4F8DF0',
  biruTua: '#3A6FCB',
};

export const TEBAL = 10;

// Atribut garis tepi yang sama untuk semua bentuk.
export const g = (isi, tebal = TEBAL) =>
  `fill="${isi}" stroke="${W.garis}" stroke-width="${tebal}" stroke-linejoin="round" stroke-linecap="round"`;
export const garis = (warna = W.garis, tebal = TEBAL) =>
  `fill="none" stroke="${warna}" stroke-width="${tebal}" stroke-linejoin="round" stroke-linecap="round"`;
