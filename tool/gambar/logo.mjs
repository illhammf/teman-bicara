// Logo: dua balon bicara yang bersentuhan. Kanvas 400×400.
import { W, g, garis } from './palet.mjs';

const wajah = (x, y, s = 1) => `
  <g transform="translate(${x} ${y}) scale(${s})">
    <ellipse cx="-32" cy="-6" rx="10" ry="14" fill="${W.garis}"/><ellipse cx="32" cy="-6" rx="10" ry="14" fill="${W.garis}"/>
    <circle cx="-28" cy="-12" r="4.5" fill="#fff"/><circle cx="36" cy="-12" r="4.5" fill="#fff"/>
    <path d="M-20 14 Q0 36 20 14" ${garis(W.garis, 9)}/>
    <ellipse cx="-54" cy="14" rx="12" ry="8" fill="${W.pipi}" opacity=".85"/><ellipse cx="54" cy="14" rx="12" ry="8" fill="${W.pipi}" opacity=".85"/>
  </g>`;

export const balonUngu = `
  <path d="M150 52 C226 52 276 100 276 164 C276 228 226 274 152 274 C140 274 128 273 118 270 C100 292 76 304 46 306 C60 288 66 268 64 248 C38 228 24 198 24 164 C24 100 74 52 150 52Z" ${g('#8E74F0', 12)}/>
  <path d="M66 118 Q86 84 124 78" ${garis('#C9BBFB', 13)}/>
  ${wajah(136, 154, 1.02)}`;
export const balonKuning = `
  <path d="M276 172 C338 172 380 212 380 264 C380 292 368 316 348 332 C346 350 352 366 364 380 C338 380 318 370 304 354 C295 356 286 357 276 357 C214 357 172 316 172 264 C172 212 214 172 276 172Z" ${g(W.kuning, 12)}/>
  <path d="M206 232 Q220 206 248 200" ${garis('#FFE59A', 12)}/>
  ${wajah(276, 264, .92)}`;

export const logo = `${balonUngu}${balonKuning}
  <path d="M296 104 L310 70 M328 122 L356 98 M342 152 L374 146" ${garis(W.kuningTua, 13)}/>`;
