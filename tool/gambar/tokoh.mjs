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
  pejam: `
    <path d="M140 180 Q158 200 176 180" ${garis(W.garis, 11)}/>
    <path d="M224 180 Q242 200 260 180" ${garis(W.garis, 11)}/>`,
  sedih: `
    <ellipse cx="158" cy="186" rx="13" ry="16" fill="${W.garis}"/>
    <ellipse cx="242" cy="186" rx="13" ry="16" fill="${W.garis}"/>
    <circle cx="163" cy="180" r="5.5" fill="#fff"/><circle cx="247" cy="180" r="5.5" fill="#fff"/>
    <path d="M134 164 Q152 158 170 146 M266 164 Q248 158 230 146" ${garis(W.garis, 9)}/>`,
  marah: `
    <ellipse cx="160" cy="188" rx="13" ry="14" fill="${W.garis}"/>
    <ellipse cx="240" cy="188" rx="13" ry="14" fill="${W.garis}"/>
    <circle cx="165" cy="184" r="4.5" fill="#fff"/><circle cx="245" cy="184" r="4.5" fill="#fff"/>
    <path d="M134 150 L182 172 M266 150 L218 172" ${garis(W.garis, 13)}/>`,
  takut: `
    <circle cx="156" cy="184" r="24" ${g('#fff', 8)}/><circle cx="244" cy="184" r="24" ${g('#fff', 8)}/>
    <circle cx="156" cy="186" r="8" fill="${W.garis}"/><circle cx="244" cy="186" r="8" fill="${W.garis}"/>
    <path d="M132 152 Q148 148 162 138 M268 152 Q252 148 238 138" ${garis(W.garis, 8)}/>`,
  bingung: `
    <ellipse cx="160" cy="184" rx="13" ry="16" fill="${W.garis}"/>
    <ellipse cx="244" cy="184" rx="13" ry="16" fill="${W.garis}"/>
    <circle cx="166" cy="176" r="5.5" fill="#fff"/><circle cx="250" cy="176" r="5.5" fill="#fff"/>
    <path d="M136 158 Q156 152 176 160 M224 148 Q244 134 264 148" ${garis(W.garis, 9)}/>`,
  layu: `
    <path d="M140 184 H176 Q174 202 158 202 Q142 202 140 184Z" fill="${W.garis}"/>
    <path d="M224 184 H260 Q258 202 242 202 Q226 202 224 184Z" fill="${W.garis}"/>
    <path d="M136 182 H180 M220 182 H264" ${garis(W.garis, 10)}/>
    <path d="M146 214 Q158 220 170 214 M230 214 Q242 220 254 214" ${garis(W.kulitTua, 6)}/>`,
  melirik: `
    <path d="M140 180 H176 Q174 202 158 202 Q142 202 140 180Z" ${g('#fff', 7)}/>
    <path d="M224 180 H260 Q258 202 242 202 Q226 202 224 180Z" ${g('#fff', 7)}/>
    <circle cx="166" cy="188" r="8" fill="${W.garis}"/><circle cx="250" cy="188" r="8" fill="${W.garis}"/>
    <path d="M134 178 H182 M218 178 H266" ${garis(W.garis, 11)}/>`,
};

const MULUT = {
  bicara: `
    <path d="M176 210 Q200 218 224 210 Q222 246 200 246 Q178 246 176 210Z" ${g(W.mulut, 8)}/>
    <path d="M186 236 Q200 226 214 236 Q208 243 200 243 Q192 243 186 236Z" fill="${W.lidah}"/>`,
  tawa: `
    <path d="M164 206 Q200 218 236 206 Q234 254 200 254 Q166 254 164 206Z" ${g(W.mulut, 8)}/>
    <path d="M180 240 Q200 224 220 240 Q212 250 200 250 Q188 250 180 240Z" fill="${W.lidah}"/>
    <path d="M174 211 Q200 220 226 211 L225 219 Q200 227 175 219Z" fill="#fff"/>`,
  senyum: `<path d="M170 216 Q200 246 230 216" ${garis(W.garis, 10)}/>`,
  murung: `<path d="M174 242 Q200 216 226 242" ${garis(W.garis, 10)}/>`,
  datar: `<path d="M176 234 H224" ${garis(W.garis, 10)}/>`,
  miring: `<path d="M178 238 Q198 226 224 230" ${garis(W.garis, 10)}/>`,
  gemetar: `<path d="M164 238 q9 -14 18 0 t18 0 t18 0 t18 0" ${garis(W.garis, 9)}/>`,
  geram: `
    <rect x="164" y="214" width="72" height="34" rx="14" ${g('#fff', 8)}/>
    <path d="M168 231 H232 M188 216 V246 M212 216 V246" ${garis(W.garis, 5)}/>`,
  menguap: `
    <ellipse cx="200" cy="232" rx="25" ry="28" ${g(W.mulut, 8)}/>
    <path d="M182 246 Q200 228 218 246 Q210 256 200 256 Q190 256 182 246Z" fill="${W.lidah}"/>`,
};

const PONI = `
    <path d="M86 172 C70 88 122 36 192 34 C186 20 196 8 214 8 C208 18 212 26 222 36 C290 44 328 96 314 172
             C306 160 298 146 292 130 C262 136 232 128 214 108 C192 134 146 142 112 132 C104 146 96 160 86 172Z" ${g(W.rambut)}/>
    <path d="M128 84 Q150 58 186 56" ${garis(W.rambutTerang, 9)}/>`;

export const kepala = ({ mata = 'buka', mulut = 'bicara', rambut = PONI } = {}) => `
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
    ${rambut}
  </g>`;

export const badanWarna = (baju, kerah) => `
  <path d="M112 396 C108 326 134 280 200 276 C266 280 292 326 288 396Z" ${g(baju)}/>
  <path d="M168 280 Q200 306 232 280" ${garis(kerah, 9)}/>`;
export const badan = badanWarna(W.ungu, W.kuning);

// Lengan baju di depan badan, mengikuti garis `d`.
export const lengan = (d, baju = W.ungu) => `
  <path d="${d}" ${garis(W.garis, 54)}/>
  <path d="${d}" ${garis(baju, 34)}/>`;

// Teman tokoh utama: rambut panjang, baju kuning.
export const teman = (wajah) => `
  <path d="M84 150 C70 220 64 288 92 322 H308 C336 288 330 220 316 150Z" ${g(W.rambutTeman)}/>
  ${badanWarna(W.kuning, W.ungu)}
  ${kepala({ ...wajah, rambut: `
    <path d="M84 196 C64 96 122 34 200 34 C278 34 336 96 316 196 C300 178 290 156 284 132 C236 140 176 126 150 104 C142 138 116 172 84 196Z" ${g(W.rambutTeman)}/>
    <path d="M128 84 Q150 58 186 56" ${garis('#5E5470', 9)}/>
    <circle cx="292" cy="92" r="17" ${g(W.merah, 8)}/>` })}`;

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

// Menempatkan gambar lain: diperkecil `s` kali dengan pusat kanvasnya di x,y.
export const taruh = (isi, s, x, y, putar = 0) =>
  `<g transform="translate(${x} ${y}) rotate(${putar}) scale(${s}) translate(-200 -200)">${isi}</g>`;

// Balon pikiran dengan dua gelembung menuju kepala.
export const pikiran = (x, y, lebar, tinggi, gelembung) => `
  ${gelembung.map(([gx, gy, r]) => `<circle cx="${gx}" cy="${gy}" r="${r}" ${g(W.putih, 8)}/>`).join('')}
  <rect x="${x - lebar / 2}" y="${y - tinggi / 2}" width="${lebar}" height="${tinggi}" rx="${Math.min(lebar, tinggi) * 0.46}" ${g(W.putih)}/>`;

export const tetes = (x, y, s = 1, warna = W.air) => `
  <g transform="translate(${x} ${y}) scale(${s})">
    <path d="M0 -30 C14 -8 22 2 22 14 C22 28 12 36 0 36 C-12 36 -22 28 -22 14 C-22 2 -14 -8 0 -30Z" ${g(warna, 8 / s)}/>
    <path d="M-10 14 Q-9 22 -2 25" ${garis('#fff', 6)}/>
  </g>`;
