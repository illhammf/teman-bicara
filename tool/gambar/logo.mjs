// Logo: dua balon bicara yang bersentuhan. Kanvas 400×400.
import { W, g, garis } from './palet.mjs';

// Mata dan mulut maskot. Berpusat di 0,0.
const MATA = {
  buka: `
    <ellipse cx="-32" cy="-6" rx="10" ry="14" fill="${W.garis}"/><ellipse cx="32" cy="-6" rx="10" ry="14" fill="${W.garis}"/>
    <circle cx="-28" cy="-12" r="4.5" fill="#fff"/><circle cx="36" cy="-12" r="4.5" fill="#fff"/>`,
  tidur: `<path d="M-46 -4 Q-32 10 -18 -4 M18 -4 Q32 10 46 -4" ${garis(W.garis, 9)}/>`,
  cemas: `
    <ellipse cx="-32" cy="0" rx="10" ry="13" fill="${W.garis}"/><ellipse cx="32" cy="0" rx="10" ry="13" fill="${W.garis}"/>
    <circle cx="-28" cy="-6" r="4.5" fill="#fff"/><circle cx="36" cy="-6" r="4.5" fill="#fff"/>
    <path d="M-50 -26 Q-38 -36 -22 -36 M50 -26 Q38 -36 22 -36" ${garis(W.garis, 8)}/>`,
};
const MULUT = {
  senyum: `<path d="M-20 14 Q0 36 20 14" ${garis(W.garis, 9)}/>`,
  bicara: `<path d="M-20 12 Q0 20 20 12 Q20 42 0 42 Q-20 42 -20 12Z" ${g(W.mulut, 7)}/>`,
  kecil: `<path d="M-8 24 Q0 30 8 24" ${garis(W.garis, 8)}/>`,
  cemas: `<path d="M-16 30 Q0 14 16 30" ${garis(W.garis, 9)}/>`,
};
const wajah = (x, y, s = 1, mata = 'buka', mulut = 'senyum') => `
  <g transform="translate(${x} ${y}) scale(${s})">
    ${MATA[mata]}
    ${MULUT[mulut]}
    <ellipse cx="-54" cy="14" rx="12" ry="8" fill="${W.pipi}" opacity=".85"/><ellipse cx="54" cy="14" rx="12" ry="8" fill="${W.pipi}" opacity=".85"/>
  </g>`;

const unguDengan = (mata, mulut) => `
  <path d="M150 52 C226 52 276 100 276 164 C276 228 226 274 152 274 C140 274 128 273 118 270 C100 292 76 304 46 306 C60 288 66 268 64 248 C38 228 24 198 24 164 C24 100 74 52 150 52Z" ${g('#8E74F0', 12)}/>
  <path d="M66 118 Q86 84 124 78" ${garis('#C9BBFB', 13)}/>
  ${wajah(136, 154, 1.02, mata, mulut)}`;
const kuningDengan = (mata, mulut) => `
  <path d="M276 172 C338 172 380 212 380 264 C380 292 368 316 348 332 C346 350 352 366 364 380 C338 380 318 370 304 354 C295 356 286 357 276 357 C214 357 172 316 172 264 C172 212 214 172 276 172Z" ${g(W.kuning, 12)}/>
  <path d="M206 232 Q220 206 248 200" ${garis('#FFE59A', 12)}/>
  ${wajah(276, 264, .92, mata, mulut)}`;

export const balonUngu = unguDengan('buka', 'senyum');
export const balonKuning = kuningDengan('buka', 'senyum');

// Bagian maskot yang digerakkan sendiri-sendiri di aplikasi. Semuanya memakai
// kanvas yang sama, jadi cukup ditumpuk supaya posisinya pas.
export const maskot = {
  ungu: balonUngu,
  ungu_bicara: unguDengan('buka', 'bicara'),
  kuning: balonKuning,
  kuning_bicara: kuningDengan('buka', 'bicara'),
};

// Maskot untuk layar kosong dan layar gagal memuat.
const huruf = (x, y, s) => `<path transform="translate(${x} ${y}) scale(${s})" d="M0 0 H30 L0 38 H30" ${garis(W.unguTua, 12 / s)}/>`;
export const maskotTidur = `${unguDengan('tidur', 'kecil')}${kuningDengan('tidur', 'kecil')}
  ${huruf(288, 104, .9)}${huruf(330, 46, 1.25)}`;
export const maskotCemas = `${unguDengan('cemas', 'cemas')}${kuningDengan('cemas', 'cemas')}
  <g transform="translate(332 92)">
    <path d="M-44 -8 Q0 -48 44 -8 M-24 16 Q0 -6 24 16" ${garis(W.garis, 14)}/>
    <circle cx="0" cy="42" r="10" fill="${W.garis}"/>
    <path d="M-38 44 L38 -44" ${garis('#FFF8EC', 30)}/><path d="M-38 44 L38 -44" ${garis(W.merah, 13)}/>
  </g>`;

export const logo = `${balonUngu}${balonKuning}
  <path d="M296 104 L310 70 M328 122 L356 98 M342 152 L374 146" ${garis(W.kuningTua, 13)}/>`;
