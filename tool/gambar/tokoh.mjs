// Tokoh anak Teman Bicara. Semua kartu yang menampilkan orang memakai bagian
// ini, supaya wajah dan bajunya selalu sama.
import { W, g, garis } from './palet.mjs';

const MATA = {
  buka: `
    <ellipse cx="158" cy="180" rx="13" ry="17" fill="${W.garis}"/>
    <ellipse cx="242" cy="180" rx="13" ry="17" fill="${W.garis}"/>
    <circle cx="163" cy="173" r="5.5" fill="#fff"/><circle cx="247" cy="173" r="5.5" fill="#fff"/>
    <circle cx="153" cy="187" r="2.6" fill="#fff"/><circle cx="237" cy="187" r="2.6" fill="#fff"/>`,
  senyum: `
    <path d="M140 186 Q158 162 176 186" ${garis(W.garis, 11)}/>
    <path d="M224 186 Q242 162 260 186" ${garis(W.garis, 11)}/>`,
};

const MULUT = {
  bicara: `
    <path d="M176 210 Q200 218 224 210 Q222 246 200 246 Q178 246 176 210Z" ${g(W.mulut, 8)}/>
    <path d="M186 236 Q200 226 214 236 Q208 243 200 243 Q192 243 186 236Z" fill="${W.lidah}"/>`,
  tawa: `
    <path d="M164 206 Q200 218 236 206 Q234 254 200 254 Q166 254 164 206Z" ${g(W.mulut, 8)}/>
    <path d="M180 240 Q200 224 220 240 Q212 250 200 250 Q188 250 180 240Z" fill="${W.lidah}"/>
    <path d="M174 211 Q200 220 226 211 L225 219 Q200 227 175 219Z" fill="#fff"/>`,
};

export const kepala = ({ mata = 'buka', mulut = 'bicara' } = {}) => `
  <g>
    <circle cx="91" cy="184" r="23" ${g(W.kulit)}/>
    <circle cx="309" cy="184" r="23" ${g(W.kulit)}/>
    <path d="M94 184 q-10 -4 -12 6" ${garis(W.kulitTua, 6)}/>
    <path d="M306 184 q10 -4 12 6" ${garis(W.kulitTua, 6)}/>
    <path d="M94 168 C94 96 142 64 200 64 C258 64 306 96 306 168 C306 236 260 272 200 272 C140 272 94 236 94 168Z" ${g(W.kulit)}/>
    <ellipse cx="128" cy="216" rx="19" ry="12" fill="${W.pipi}" opacity=".75"/>
    <ellipse cx="272" cy="216" rx="19" ry="12" fill="${W.pipi}" opacity=".75"/>
    ${MATA[mata]}
    ${MULUT[mulut]}
    <path d="M86 172 C70 88 122 36 192 34 C186 20 196 8 214 8 C208 18 212 26 222 36 C290 44 328 96 314 172
             C306 160 298 146 292 130 C262 136 232 128 214 108 C192 134 146 142 112 132 C104 146 96 160 86 172Z" ${g(W.rambut)}/>
    <path d="M128 84 Q150 58 186 56" ${garis(W.rambutTerang, 9)}/>
  </g>`;

export const badan = `
  <path d="M112 396 C108 326 134 280 200 276 C266 280 292 326 288 396Z" ${g(W.ungu)}/>
  <path d="M168 280 Q200 306 232 280" ${garis(W.kuning, 9)}/>`;

// Garis-garis kecil penanda suara atau semangat.
export const percik = (x, y, putar = 0, warna = W.kuning, skala = 1) => `
  <g transform="translate(${x} ${y}) rotate(${putar}) scale(${skala})">
    ${[-34, 0, 34].map((a) => `<path d="M0 -26 V-54" transform="rotate(${a})" ${garis(W.garis, 21)}/>`).join('')}
    ${[-34, 0, 34].map((a) => `<path d="M0 -26 V-54" transform="rotate(${a})" ${garis(warna, 11)}/>`).join('')}
  </g>`;

// Kepalan tangan, berpusat di 0,0.
export const kepalan = (x, y, putar = 0) => `
  <g transform="translate(${x} ${y}) rotate(${putar})">
    <path d="M-28 4 C-30 -22 -14 -30 0 -30 C18 -30 30 -20 28 4 C28 22 16 30 0 30 C-16 30 -27 22 -28 4Z" ${g(W.kulit)}/>
    <path d="M-10 -8 V8 M6 -8 V8" ${garis(W.kulitTua, 6)}/>
  </g>`;
