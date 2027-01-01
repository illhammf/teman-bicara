// Gambar kartu. Nama kunci = label kartu; ukuran kanvas 400×400.
import { W, g, garis } from './palet.mjs';
import { kepala, badan, percik, kepalan } from './tokoh.mjs';

// Beberapa bentuk menjadi satu badan dengan satu garis tepi, tanpa garis di
// tempat bentuk-bentuk itu bertemu.
export const gabung = (isi, bentuk) => {
  const d = bentuk.join(' ');
  return `<path d="${d}" ${g(isi, 20)}/><path d="${d}" fill="${isi}"/>`;
};

// Jari dengan ujung membulat; (x, y) ujung atas, `t` panjang, `a` kemiringan.
export const jari = (x, y, t, a) => {
  const r = 18;
  const s = Math.sin((a * Math.PI) / 180);
  const c = Math.cos((a * Math.PI) / 180);
  // Diputar terhadap pangkal jari.
  const p = (dx, dy) => `${(x + dx * c - dy * s).toFixed(1)} ${(y + t + dx * s + dy * c).toFixed(1)}`;
  return `M${p(-r, 0)} L${p(-r, -t + r)} A${r} ${r} 0 0 1 ${p(r, -t + r)} L${p(r, 0)}Z`;
};

// Kartu tanpa tokoh: gambarnya dibesarkan sampai memenuhi kanvas.
export const tanpaTokoh = new Set(['makan', 'minum', 'toilet', 'tolong']);

export const kartu = {
  saya: `
    ${badan}
    ${kepala({ mata: 'buka', mulut: 'bicara' })}
    <path d="M106 398 C84 372 86 326 122 318 L158 312 L162 360 L140 366 L146 398Z" ${g(W.ungu)}/>
    <path d="M152 310 C170 304 186 304 196 311 L234 317 C247 319 247 339 233 340 L207 341 C206 357 194 365 176 363 L156 361Z" ${g(W.kulit)}/>
    <path d="M194 327 H206 M188 343 H203" ${garis(W.kulitTua, 6)}/>
    ${percik(330, 262, 78)}`,

  makan: `
    <g transform="translate(292 150) rotate(32)">
      <path d="M-9 -20 H9 L12 120 H-12Z" ${g(W.abu)}/>
      <ellipse cx="0" cy="-52" rx="34" ry="44" ${g(W.abuMuda)}/>
      <path d="M-12 -66 Q-10 -78 0 -82" ${garis('#fff', 8)}/>
    </g>
    <path d="M58 214 C44 188 62 164 88 168 C90 138 124 124 146 140 C160 114 204 112 218 138 C244 122 280 140 278 168 C310 164 332 188 320 214Z" ${g(W.putih)}/>
    <path d="M104 178 l10 -6 M150 160 l10 5 M128 194 l11 -3" ${garis('#D5D8E6', 7)}/>
    <path d="M214 214 C196 196 204 170 226 172 C230 150 258 146 268 164 C290 160 304 180 294 196 C300 204 298 212 294 216Z" ${g(W.hijau)}/>
    <path d="M236 192 q10 -14 22 -4 M266 194 q8 -10 16 -2" ${garis(W.hijauTua, 7)}/>
    <path d="M116 220 C104 190 132 166 166 172 C200 166 230 184 226 220Z" ${g(W.cokelat)}/>
    <path d="M140 196 q12 -12 28 -8" ${garis('#E9A765', 8)}/>
    <path d="M40 212 H338 C338 292 290 342 236 350 V362 H142 V350 C88 342 40 292 40 212Z" ${g(W.merah)}/>
    <path d="M52 246 C60 262 318 262 326 246" ${garis(W.merahTua, 9)}/>
    <path d="M78 274 C88 298 104 314 124 324" ${garis('#FFB0A3', 11)}/>
    <path d="M118 92 q-14 -16 0 -32 q14 -16 0 -32 M186 84 q-14 -16 0 -32 q14 -16 0 -32" ${garis(W.garis, 18)}/>
    <path d="M118 92 q-14 -16 0 -32 q14 -16 0 -32 M186 84 q-14 -16 0 -32 q14 -16 0 -32" ${garis('#fff', 8)}/>`,

  minum: `
    <path d="M92 92 H308 L284 350 C282 366 272 374 256 374 H144 C128 374 118 366 116 350Z" fill="#F2FAFF"/>
    <path d="M196 330 L250 40 L308 28" ${garis(W.garis, 36)}/>
    <path d="M196 330 L250 40 L308 28" ${garis(W.kuning, 17)}/>
    <path d="M104 176 C140 158 170 194 204 176 C238 158 266 190 296 176 L281 350 C280 364 270 371 256 371 H144 C130 371 120 364 119 350Z" fill="${W.air}" opacity=".88"/>
    <path d="M104 176 C140 158 170 194 204 176 C238 158 266 190 296 176" ${garis(W.garis, 8)}/>
    <circle cx="164" cy="262" r="11" fill="${W.airMuda}"/><circle cx="252" cy="296" r="14" fill="${W.airMuda}"/><circle cx="170" cy="330" r="8" fill="${W.airMuda}"/>
    <path d="M126 124 L138 250" ${garis('#fff', 13)}/>
    <path d="M92 92 H308 L284 350 C282 366 272 374 256 374 H144 C128 374 118 366 116 350Z" ${garis()}/>`,

  toilet: `
    <rect x="98" y="30" width="204" height="36" rx="16" ${g(W.putih)}/>
    <path d="M112 66 H288 L280 178 H120Z" ${g(W.putih)}/>
    <path d="M136 84 L140 150" ${garis(W.abuMuda, 13)}/>
    <rect x="176" y="88" width="48" height="20" rx="10" ${g(W.kuning, 8)}/>
    <path d="M152 292 H248 C246 326 256 346 276 372 H124 C144 346 154 326 152 292Z" ${g(W.putih)}/>
    <path d="M78 214 C82 276 128 314 200 314 C272 314 318 276 322 214Z" ${g(W.putih)}/>
    <path d="M108 252 C120 274 138 286 158 292" ${garis(W.abuMuda, 13)}/>
    <ellipse cx="200" cy="208" rx="128" ry="42" ${g(W.putih)}/>
    <ellipse cx="200" cy="210" rx="92" ry="23" ${g(W.air, 8)}/>
    <path d="M142 208 q22 -10 46 -8" ${garis(W.airMuda, 8)}/>`,

  senang: `
    <path d="M136 372 C96 366 66 330 58 268" ${garis(W.garis, 56)}/>
    <path d="M264 372 C304 366 334 330 342 268" ${garis(W.garis, 56)}/>
    ${badan}
    <path d="M140 366 C100 360 70 326 60 276" ${garis(W.ungu, 36)}/>
    <path d="M260 366 C300 360 330 326 340 276" ${garis(W.ungu, 36)}/>
    ${kepalan(52, 250, -12)}
    ${kepalan(348, 250, 12)}
    ${kepala({ mata: 'senyum', mulut: 'tawa' })}
    ${percik(62, 92, -42)}
    ${percik(338, 92, 42)}`,

  tolong: `
    <g transform="translate(-10 14) rotate(-112 200 220)">
      ${gabung(W.kulit, [
        'M158 290 H246 V380 H158Z',
        'M116 214 C116 206 274 206 274 214 V270 C274 310 244 332 196 332 C148 332 116 310 116 270Z',
        ...[[136, 132, 106, -10], [177, 96, 140, -3], [217, 96, 140, 4], [254, 134, 106, 11]]
          .map(([x, y, t, a]) => jari(x, y, t, a)),
        'M250 262 C276 250 292 226 306 206 C322 186 352 204 342 230 C328 268 302 302 256 322Z',
      ])}
      <path d="M146 262 Q190 240 240 262 M158 298 Q206 300 236 258" ${garis(W.kulitTua, 7)}/>
      <path d="M134 346 H268 L276 420 H126Z" ${g(W.ungu)}/>
      <path d="M133 366 H270" ${garis(W.kuning, 12)}/>
    </g>
    ${percik(74, 112, -52, W.kuning, 0.9)}`,
};
