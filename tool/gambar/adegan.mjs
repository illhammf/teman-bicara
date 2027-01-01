// Gambar tiga halaman perkenalan. Kanvas 600×480.
import { W, g, garis } from './palet.mjs';
import { kepala, badan, percik, kepalan } from './tokoh.mjs';
import { kartu } from './kartu.mjs';
import { fitur } from './fitur.mjs';
import { balonUngu, balonKuning, maskot } from './logo.mjs';

const taruh = (x, y, skala, isi, putar = 0) =>
  `<g transform="translate(${x} ${y}) rotate(${putar}) scale(${skala}) translate(-200 -200)">${isi}</g>`;

const tangan = (x1, y1, x2, y2, lengkung) => `
  <path d="M${x1} ${y1} Q${lengkung} ${x2} ${y2}" ${garis(W.garis, 66)}/>
  <path d="M${x1} ${y1} Q${lengkung} ${x2} ${y2}" ${garis(W.ungu, 46)}/>`;

const papan = (x, y, putar, warna, isi, skala = .36) => `
  <g transform="translate(${x} ${y}) rotate(${putar})">
    <rect x="-78" y="-92" width="156" height="184" rx="28" ${g(warna)}/>
    <g transform="translate(0 -14) scale(${skala}) translate(-200 -200)">${isi}</g>
    <path d="M-32 68 H32" ${garis(W.garis, 12)}/>
  </g>`;

export const adegan = {
  // Anak melambai, kedua balon menyapa.
  kenalan: `
    ${taruh(132, 168, .74, maskot.ungu_bicara)}
    ${taruh(470, 78, .7, maskot.kuning_bicara)}
    <g transform="translate(286 300) scale(.9) translate(-200 -200)">
      ${tangan(280, 350, 374, 268, '350 344')}
      ${kepalan(376, 246, 12)}
      ${percik(404, 214, 40, W.kuning, .8)}
      ${badan}${kepala({ mata: 'senyum', mulut: 'tawa' })}
    </g>`,

  // Kartu bergambar menjadi suara.
  kartu: `
    ${papan(118, 178, -10, '#92C0FF', kartu.saya)}
    ${papan(300, 138, 2, '#C2ED78', kartu.makan, .38)}
    ${papan(482, 178, 11, '#FFBC66', kartu.senang)}
    <path d="M150 330 H450 C486 330 508 350 508 384 C508 420 486 440 450 440 H196 L150 474 L156 440 H150 C114 440 92 420 92 384 C92 350 114 330 150 330Z" ${g(W.ungu)}/>
    <path d="M176 370 V398 H196 L222 420 V348 L196 370Z" ${g(W.putih, 8)}/>
    <path d="M244 366 Q256 384 244 402 M264 352 Q286 384 264 416" ${garis(W.kuning, 10)}/>
    <path d="M312 368 H448 M312 400 H408" ${garis(W.putih, 14)}/>`,

  // Semua fitur mengelilingi maskot.
  bersama: `
    ${taruh(292, 250, .78, balonUngu + balonKuning)}
    ${taruh(98, 120, .42, fitur.isyarat, -8)}
    ${taruh(506, 108, .42, fitur.jadwal, 8)}
    ${taruh(92, 368, .42, fitur.ekspresi, -4)}
    ${taruh(516, 352, .4, fitur.ingat, 6)}`,
};
