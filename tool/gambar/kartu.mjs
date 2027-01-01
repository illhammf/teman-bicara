// Gambar kartu. Nama kunci = label kartu; ukuran kanvas 400×400.
import { W, g, garis } from './palet.mjs';
import {
  kepala, badan, percik, kepalan, lengan, teman, taruh, pikiran, tetes,
} from './tokoh.mjs';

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
export const tanpaTokoh = new Set([
  'makan', 'minum', 'toilet', 'tolong', 'bermain', 'cuci tangan', 'sikat gigi',
  'ganti baju', 'berpakaian', 'sarapan', 'belajar', 'pulang', 'selesai',
  'Saya ingin ditemani', 'Saya butuh istirahat', 'Tolong bantu saya',
]);

const hati = (x, y, s, warna = W.merah) => `
  <g transform="translate(${x} ${y}) scale(${s})">
    <path d="M0 34 C-46 6 -44 -34 -18 -34 C-8 -34 -2 -28 0 -20 C2 -28 8 -34 18 -34 C44 -34 46 6 0 34Z" ${g(warna, 9 / s)}/>
    <path d="M-24 -14 Q-22 -22 -14 -23" ${garis('#FFB0A3', 7)}/>
  </g>`;

const bintang = (x, y, r, warna = W.kuning) => {
  const t = [...Array(10)].map((_, i) => {
    const a = (i * 36 - 90) * (Math.PI / 180), j = i % 2 ? r * 0.52 : r;
    return `${(x + j * Math.cos(a)).toFixed(1)} ${(y + j * Math.sin(a)).toFixed(1)}`;
  });
  return `<path d="M${t.join(' L')}Z" ${g(warna)}/>`;
};

const matahari = (x, y, r) => `
  ${[...Array(8)].map((_, i) => `<path d="M0 ${-r - 14} V${-r - 32}" transform="translate(${x} ${y}) rotate(${i * 45})" ${garis(W.garis, 22)}/>`).join('')}
  ${[...Array(8)].map((_, i) => `<path d="M0 ${-r - 14} V${-r - 32}" transform="translate(${x} ${y}) rotate(${i * 45})" ${garis(W.kuning, 12)}/>`).join('')}
  <circle cx="${x}" cy="${y}" r="${r}" ${g(W.kuning)}/>`;

const gelembung = (x, y, r) => `
  <circle cx="${x}" cy="${y}" r="${r}" ${g('#EAF7FF', 7)}/>
  <path d="M${x - r * 0.5} ${y - r * 0.05} Q${x - r * 0.45} ${y - r * 0.5} ${x} ${y - r * 0.55}" ${garis('#fff', 5)}/>`;

const zzz = (x, y) => `
  ${[[x, y, 1], [x + 40, y - 48, 0.72]].map(([zx, zy, s]) => ['garis', 'kuning'].map((w, i) =>
    `<path d="M-20 -22 H20 L-20 22 H20" transform="translate(${zx} ${zy}) scale(${s})" ${garis(W[w], (i ? 11 : 27) / (i ? 1 : 1))}/>`).join('')).join('')}`;

const kaus = (warna = W.ungu, kerah = W.kuning) => `
  <path d="M138 70 L58 112 L84 190 L122 174 V344 H278 V174 L316 190 L342 112 L262 70 C250 100 150 100 138 70Z" ${g(warna)}/>
  <path d="M138 70 C150 100 250 100 262 70" ${garis(kerah, 13)}/>
  <path d="M138 70 C150 100 250 100 262 70" ${garis(W.garis, 5)}/>
  ${bintang(200, 212, 40)}`;

// Kasur dan selimut yang sama di "tidur" dan "bangun".
const bantal = `<path d="M44 170 C30 120 60 92 104 102 H296 C340 92 370 120 356 170 C368 236 346 268 300 262 H100 C54 268 32 236 44 170Z" ${g(W.putih)}/>
  <path d="M62 150 Q58 128 80 122 M338 150 Q342 128 320 122" ${garis(W.abuMuda, 10)}/>`;
const selimut = (atas) => `
  <path d="M26 400 V${atas + 26} C26 ${atas + 6} 40 ${atas} 58 ${atas} H342 C360 ${atas} 374 ${atas + 6} 374 ${atas + 26} V400Z" ${g(W.biru)}/>
  <path d="M26 ${atas + 50} V${atas + 26} C26 ${atas + 6} 40 ${atas} 58 ${atas} H342 C360 ${atas} 374 ${atas + 6} 374 ${atas + 26} V${atas + 50}Z" ${g(W.putih)}/>`;

// Tangan terbuka dengan lengan baju; jarinya mengarah ke kiri.
const tanganTerulur = (baju, kerah) => `
  <g transform="rotate(-96 200 220)">
    ${gabung(W.kulit, [
      'M158 290 H246 V380 H158Z',
      'M116 214 C116 206 274 206 274 214 V270 C274 310 244 332 196 332 C148 332 116 310 116 270Z',
      ...[[136, 132, 106, -6], [177, 96, 140, -2], [217, 96, 140, 2], [254, 134, 106, 7]].map(([x, y, t, a]) => jari(x, y, t, a)),
      'M250 262 C276 250 292 226 306 206 C322 186 352 204 342 230 C328 268 302 302 256 322Z',
    ])}
    <path d="M146 262 Q190 240 240 262" ${garis(W.kulitTua, 8)}/>
    <path d="M134 346 H268 L278 440 H124Z" ${g(baju)}/>
    <path d="M133 366 H270" ${garis(kerah, 13)}/>
  </g>`;

const mangkuk = `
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
    <path d="M118 92 q-14 -16 0 -32 q14 -16 0 -32 M186 84 q-14 -16 0 -32 q14 -16 0 -32" ${garis('#fff', 8)}/>`;

const kloset = `
    <rect x="98" y="30" width="204" height="36" rx="16" ${g(W.putih)}/>
    <path d="M112 66 H288 L280 178 H120Z" ${g(W.putih)}/>
    <path d="M136 84 L140 150" ${garis(W.abuMuda, 13)}/>
    <rect x="176" y="88" width="48" height="20" rx="10" ${g(W.kuning, 8)}/>
    <path d="M152 292 H248 C246 326 256 346 276 372 H124 C144 346 154 326 152 292Z" ${g(W.putih)}/>
    <path d="M78 214 C82 276 128 314 200 314 C272 314 318 276 322 214Z" ${g(W.putih)}/>
    <path d="M108 252 C120 274 138 286 158 292" ${garis(W.abuMuda, 13)}/>
    <ellipse cx="200" cy="208" rx="128" ry="42" ${g(W.putih)}/>
    <ellipse cx="200" cy="210" rx="92" ry="23" ${g(W.air, 8)}/>
    <path d="M142 208 q22 -10 46 -8" ${garis(W.airMuda, 8)}/>`;

const cangkir = `
  <path d="M290 170 C356 156 358 268 282 260" ${garis(W.garis, 40)}/><path d="M290 170 C356 156 358 268 282 260" ${garis(W.kuning, 16)}/>
  <path d="M96 130 H302 L286 310 C284 328 272 336 256 336 H142 C126 336 114 328 112 310Z" ${g(W.kuning, 22)}/>`;

export const kartu = {
  saya: `
    ${badan}
    ${kepala({ mata: 'buka', mulut: 'bicara' })}
    <path d="M106 398 C84 372 86 326 122 318 L158 312 L162 360 L140 366 L146 398Z" ${g(W.ungu)}/>
    <path d="M152 310 C170 304 186 304 196 311 L234 317 C247 319 247 339 233 340 L207 341 C206 357 194 365 176 363 L156 361Z" ${g(W.kulit)}/>
    <path d="M194 327 H206 M188 343 H203" ${garis(W.kulitTua, 6)}/>
    ${percik(330, 262, 78)}`,

  makan: mangkuk,

  minum: `
    <path d="M92 92 H308 L284 350 C282 366 272 374 256 374 H144 C128 374 118 366 116 350Z" fill="#F2FAFF"/>
    <path d="M196 330 L250 40 L308 28" ${garis(W.garis, 36)}/>
    <path d="M196 330 L250 40 L308 28" ${garis(W.kuning, 17)}/>
    <path d="M104 176 C140 158 170 194 204 176 C238 158 266 190 296 176 L281 350 C280 364 270 371 256 371 H144 C130 371 120 364 119 350Z" fill="${W.air}" opacity=".88"/>
    <path d="M104 176 C140 158 170 194 204 176 C238 158 266 190 296 176" ${garis(W.garis, 8)}/>
    <circle cx="164" cy="262" r="11" fill="${W.airMuda}"/><circle cx="252" cy="296" r="14" fill="${W.airMuda}"/><circle cx="170" cy="330" r="8" fill="${W.airMuda}"/>
    <path d="M126 124 L138 250" ${garis('#fff', 13)}/>
    <path d="M92 92 H308 L284 350 C282 366 272 374 256 374 H144 C128 374 118 366 116 350Z" ${garis()}/>`,

  toilet: kloset,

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

  mau: `
    <g transform="translate(-30 42) scale(.9)">${badan}${kepala({ mata: 'buka', mulut: 'tawa' })}</g>
    ${lengan('M238 372 C300 352 322 300 326 236')}
    ${kepalan(326, 204, 8)}
    ${bintang(318, 84, 58)}
    ${percik(250, 40, -60, W.kuning, 0.7)}`,

  merasa: `
    <g transform="translate(-28 74) scale(.84)">
      ${badan}${kepala({ mata: 'pejam', mulut: 'senyum' })}
      ${lengan('M108 388 C120 372 140 362 164 358')}${kepalan(186, 346, 84)}
    </g>
    ${pikiran(302, 76, 168, 136, [[262, 176, 12]])}
    ${hati(302, 80, 1.15)}`,

  mandi: `
    <path d="M330 -2 V34" ${garis(W.garis, 24)}/>
    <path d="M276 72 C276 46 300 32 330 32 C360 32 384 46 384 72Z" ${g(W.abu)}/>
    <path d="M292 94 V112 M320 94 V126 M348 94 V112 M374 94 V126 M292 138 V156 M348 138 V156" ${garis(W.garis, 17)}/>
    <path d="M292 94 V112 M320 94 V126 M348 94 V112 M374 94 V126 M292 138 V156 M348 138 V156" ${garis(W.air, 8)}/>
    <g transform="translate(6 62) scale(.84)">
      <path d="M112 396 C108 326 134 280 200 276 C266 280 292 326 288 396Z" ${g(W.kulit)}/>
      ${kepala({ mata: 'senyum', mulut: 'tawa' })}
      <path d="M92 110 C66 92 80 52 114 58 C118 26 164 14 186 34 C206 10 254 16 262 46 C298 40 322 74 302 104 C296 124 268 130 250 116 C228 136 190 134 176 116 C152 132 110 134 92 110Z" ${g('#fff')}/>
      <path d="M126 76 q8 -12 22 -8 M206 52 q12 -10 24 -2 M252 86 q10 -8 20 0" ${garis('#CFE6F5', 8)}/>
    </g>
    <path d="M22 300 H378 V322 C378 374 340 396 300 396 H100 C60 396 22 374 22 322Z" ${g(W.airMuda)}/>
    <path d="M48 338 C52 358 64 368 82 374" ${garis('#fff', 11)}/>
    ${gelembung(66, 284, 28)}${gelembung(112, 300, 22)}${gelembung(306, 296, 24)}${gelembung(346, 276, 28)}${gelembung(42, 214, 15)}`,

  bermain: `
    <rect x="28" y="244" width="124" height="124" rx="18" ${g(W.hijau)}/>
    <rect x="62" y="116" width="118" height="118" rx="18" transform="rotate(-7 121 175)" ${g(W.kuning)}/>
    <circle cx="90" cy="306" r="32" ${g(W.putih, 9)}/>
    <g transform="rotate(-7 121 175)">${hati(121, 177, 0.8)}</g>
    <circle cx="268" cy="262" r="108" ${g(W.putih)}/>
    <path d="M268 262 C226 236 200 200 204 175 A108 108 0 0 1 300 159 C310 190 300 230 268 262Z" ${g(W.merah, 9)}/>
    <path d="M268 262 C318 250 356 258 374 284 A108 108 0 0 1 316 358 C286 338 268 300 268 262Z" ${g(W.biru, 9)}/>
    <path d="M268 262 C244 306 212 328 186 332 A108 108 0 0 1 161 246 C196 234 236 240 268 262Z" ${g(W.kuning, 9)}/>
    <circle cx="268" cy="262" r="108" ${garis()}/>
    <circle cx="268" cy="262" r="17" ${g(W.putih, 9)}/>`,

  tidur: `
    ${bantal}
    <g transform="translate(0 28)">${kepala({ mata: 'pejam', mulut: 'senyum' })}</g>
    ${selimut(284)}
    ${zzz(326, 76)}`,

  bangun: `
    ${matahari(338, 68, 27)}
    <path d="M150 330 C96 316 62 268 54 196 M250 330 C304 316 338 268 346 226" ${garis(W.garis, 54)}/>
    <g transform="translate(0 20)">${badan}</g>
    <path d="M150 330 C96 316 62 268 54 196 M250 330 C304 316 338 268 346 226" ${garis(W.ungu, 34)}/>
    ${kepalan(52, 166, -10)}${kepalan(348, 200, 10)}
    <g transform="translate(0 14)">${kepala({ mata: 'senyum', mulut: 'menguap' })}</g>
    ${selimut(322)}`,

  sedih: `
    ${badan}
    ${kepala({ mata: 'sedih', mulut: 'murung' })}
    ${tetes(134, 232, 0.72)}${tetes(266, 242, 0.72)}`,

  lapar: `
    <g transform="translate(-34 62) scale(.86)">
      ${badan}${kepala({ mata: 'sedih', mulut: 'menguap' })}
      ${lengan('M116 372 C120 356 138 350 156 352')}${lengan('M284 372 C280 356 262 350 244 352')}
      ${kepalan(174, 352, 80)}${kepalan(228, 352, -80)}
    </g>
    ${pikiran(296, 82, 200, 164, [[268, 188, 12]])}
    ${taruh(mangkuk, 0.38, 302, 84)}`,

  pipis: `
    <g transform="translate(-36 66) scale(.84)">
      ${badan}${kepala({ mata: 'sedih', mulut: 'gemetar' })}
      ${lengan('M112 372 C124 378 150 384 172 388')}${lengan('M288 372 C276 378 250 384 228 388')}
    </g>
    ${pikiran(288, 108, 222, 216, [[276, 240, 13]])}
    ${taruh(kloset, 0.5, 256, 108)}
    ${tetes(354, 104, 1.05, W.kuning)}`,

  BAB: `
    <rect x="104" y="96" width="192" height="30" rx="14" ${g(W.putih)}/>
    <path d="M116 126 H284 L278 262 H122Z" ${g(W.putih)}/>
    <path d="M150 340 H250 C250 364 258 380 270 396 H130 C142 380 150 364 150 340Z" ${g(W.putih)}/>
    <path d="M84 262 C88 322 134 356 200 356 C266 356 312 322 316 262Z" ${g(W.putih)}/>
    <ellipse cx="200" cy="260" rx="120" ry="30" ${g(W.abuMuda)}/>
    <path d="M166 268 C138 276 126 296 126 340 M234 268 C262 276 274 296 274 340" ${garis(W.garis, 52)}/>
    <path d="M166 268 C138 276 126 296 126 340 M234 268 C262 276 274 296 274 340" ${garis(W.biru, 32)}/>
    <path d="M92 372 C92 350 108 344 126 344 C144 344 152 354 152 372Z" ${g(W.merah)}/>
    <path d="M308 372 C308 350 292 344 274 344 C256 344 248 354 248 372Z" ${g(W.merah)}/>
    <path d="M136 278 C132 214 152 184 200 182 C248 184 268 214 264 278Z" ${g(W.ungu)}/>
    <g transform="translate(200 104) scale(.68) translate(-200 -168)">${kepala({ mata: 'pejam', mulut: 'gemetar' })}</g>
    <path d="M176 186 Q200 202 224 186" ${garis(W.kuning, 8)}/>
    <g transform="translate(146 260) scale(.72)">${kepalan(0, 0, 20)}</g><g transform="translate(254 260) scale(.72)">${kepalan(0, 0, -20)}</g>
    ${percik(304, 62, 50, W.kuning, 0.7)}${percik(96, 62, -50, W.kuning, 0.7)}`,

  'cuci tangan': `
    <path d="M60 40 H210 C262 40 286 70 286 116 V134 H226 V122 C226 106 218 98 202 98 H60Z" ${g(W.abu)}/>
    <path d="M84 60 H202" ${garis('#fff', 10)}/>
    <rect x="28" y="22" width="40" height="96" rx="14" ${g(W.abu)}/>
    <path d="M118 40 V14 M92 12 H146" ${garis(W.garis, 26)}/><path d="M118 40 V14 M92 12 H146" ${garis(W.merah, 11)}/>
    <path d="M234 138 H278 L286 262 H226Z" fill="${W.air}"/>
    <path d="M234 138 L226 262 M278 138 L286 262" ${garis(W.garis, 9)}/>
    <path d="M250 152 V236" ${garis('#fff', 8)}/>
    ${gabung(W.kulit, [
      'M28 262 L120 246 C160 238 206 244 250 262 C270 270 272 292 252 294 L190 290 L262 312 C282 320 278 344 256 342 L150 340 C104 346 70 342 28 348Z',
    ])}
    ${gabung(W.kulit, [
      'M384 250 L330 246 C296 242 254 250 220 268 C202 280 210 298 228 296 L272 288 L210 320 C194 332 206 350 224 346 L320 334 C346 338 364 338 384 336Z',
    ])}
    <path d="M222 320 L262 302 M240 334 L286 316" ${garis(W.kulitTua, 7)}/>
    <path d="M14 250 L66 242 L70 352 L14 360Z" ${g(W.ungu)}/><path d="M60 246 L64 350" ${garis(W.kuning, 9)}/>
    <path d="M392 240 L346 238 L342 346 L392 346Z" ${g(W.ungu)}/><path d="M352 242 L350 342" ${garis(W.kuning, 9)}/>
    ${gelembung(170, 236, 24)}${gelembung(306, 224, 20)}${gelembung(134, 208, 14)}${gelembung(210, 366, 20)}${gelembung(262, 372, 13)}`,

  'sikat gigi': `
    <g transform="translate(-26 6)">    <path d="M104 126 C60 126 40 166 48 212 C54 246 72 262 78 300 C84 338 90 368 112 368 C138 368 128 300 158 300 C188 300 178 368 204 368 C226 368 232 338 238 300 C244 262 262 246 268 212 C276 166 256 126 212 126 C188 126 180 138 158 138 C136 138 128 126 104 126Z" ${g(W.putih)}/>
    <path d="M70 206 C64 178 76 156 98 152" ${garis('#DDE9F5', 12)}/>
    <ellipse cx="124" cy="212" rx="11" ry="15" fill="${W.garis}"/><ellipse cx="192" cy="212" rx="11" ry="15" fill="${W.garis}"/>
    <circle cx="128" cy="206" r="4.5" fill="#fff"/><circle cx="196" cy="206" r="4.5" fill="#fff"/>
    <path d="M138 234 Q158 256 178 234" ${garis(W.garis, 9)}/>
    <ellipse cx="96" cy="236" rx="14" ry="9" fill="${W.pipi}" opacity=".75"/><ellipse cx="220" cy="236" rx="14" ry="9" fill="${W.pipi}" opacity=".75"/></g>
    <g transform="translate(62 22) rotate(14 260 190)">
      <rect x="236" y="34" width="44" height="324" rx="22" ${g(W.ungu)}/>
      <path d="M258 190 V320" ${garis(W.unguMuda, 11)}/>
      <path d="M236 52 H202 C196 52 192 56 192 62 V144 C192 150 196 154 202 154 H236Z" ${g(W.putih)}/>
      <path d="M194 78 H232 M194 103 H232 M194 128 H232" ${garis(W.air, 8)}/>
    </g>
    ${gelembung(188, 84, 24)}${gelembung(140, 100, 14)}${gelembung(214, 40, 14)}`,

  'ganti baju': `
    ${taruh(kaus(), 0.74, 200, 200)}
    ${[0, 180].map((a) => `<g transform="rotate(${a} 200 200)">
      <path d="M60 128 C92 66 152 30 222 36 C258 38 290 52 318 76" ${garis(W.garis, 34)}/>
      <path d="M346 34 L350 118 L268 104Z" ${g(W.kuning, 18)}/>
      <path d="M60 128 C92 66 152 30 222 36 C258 38 290 52 318 76" ${garis(W.kuning, 15)}/>
      <path d="M346 34 L350 118 L268 104Z" fill="${W.kuning}"/>
    </g>`).join('')}`,

  istirahat: `
    <path d="M58 250 V150 C58 84 112 50 200 50 C288 50 342 84 342 150 V250Z" ${g(W.hijau)}/>
    <path d="M90 146 C92 108 120 86 160 80" ${garis('#A6E08D', 11)}/>
    <g transform="translate(200 236) rotate(-5) scale(.84) translate(-200 -200)">${badan}${kepala({ mata: 'pejam', mulut: 'senyum' })}</g>
    <path d="M12 274 C12 236 72 232 84 270 L96 400 H28Z" ${g(W.hijau)}/>
    <path d="M388 274 C388 236 328 232 316 270 L304 400 H372Z" ${g(W.hijau)}/>
    ${lengan('M118 396 C126 384 140 376 158 372')}${lengan('M282 396 C274 384 260 376 242 372')}
    ${taruh(cangkir, 0.36, 206, 352)}
    <g transform="translate(160 366) scale(.8)">${kepalan(0, 0, 84)}</g><g transform="translate(240 366) scale(.8)">${kepalan(0, 0, -84)}</g>`,

  sakit: `
    ${badan}
    ${kepala({ mata: 'layu', mulut: 'murung' })}
    <path d="M108 142 C146 156 250 156 292 138 L288 98 C244 116 156 114 112 102Z" ${g(W.airMuda)}/>
    <path d="M136 124 Q190 136 250 124" ${garis('#fff', 9)}/>
    <ellipse cx="126" cy="222" rx="24" ry="15" fill="${W.merah}" opacity=".5"/><ellipse cx="274" cy="222" rx="24" ry="15" fill="${W.merah}" opacity=".5"/>
    <g transform="translate(222 240) rotate(-34)">
      <rect x="0" y="-13" width="128" height="26" rx="13" ${g(W.putih, 9)}/>
      <path d="M16 0 H82" ${garis(W.merah, 9)}/>
      <path d="M96 -8 V0 M110 -8 V0" ${garis(W.garis, 5)}/>
    </g>
    <path d="M338 92 q-16 -14 0 -30 q14 -14 0 -30 M368 108 q-14 -12 0 -26" ${garis(W.garis, 20)}/>
    <path d="M338 92 q-16 -14 0 -30 q14 -14 0 -30 M368 108 q-14 -12 0 -26" ${garis(W.merah, 9)}/>`,

  berpakaian: `
    ${taruh(kaus(), 0.72, 128, 168, -6)}
    <g transform="rotate(7 288 260)">
      <path d="M214 136 H362 L372 372 H304 L288 226 L272 372 H204Z" ${g(W.biru)}/>
      <path d="M212 166 H364" ${garis(W.garis, 8)}/>
      <rect x="274" y="134" width="28" height="32" rx="6" ${g(W.kuning, 8)}/>
      <path d="M210 346 H274 M302 346 H370" ${garis('#9CC0FA', 10)}/>
      <path d="M232 190 Q236 214 220 222 M344 190 Q340 214 356 222" ${garis(W.biruTua, 8)}/>
    </g>`,

  sarapan: `
    ${matahari(112, 96, 44)}
    <path d="M262 60 H372 L360 220 H274Z" ${g(W.putih)}/>
    <path d="M268 112 H366 L358 214 H278Z" fill="#F3ECFF"/>
    <path d="M262 60 H372 L360 220 H274Z" ${garis()}/>
    <path d="M282 132 L286 190" ${garis('#fff', 9)}/>
    <path d="M44 228 C60 186 120 184 148 200 C180 176 236 178 262 202 C294 184 336 196 352 228Z" ${g('#FFF4DC')}/>
    ${[[102, 208, W.kuningTua], [156, 196, W.cokelat], [214, 206, W.kuningTua], [270, 210, W.cokelat], [312, 216, W.kuningTua]]
      .map(([x, y, w]) => `<circle cx="${x}" cy="${y}" r="19" ${g(w, 8)}/><circle cx="${x}" cy="${y}" r="5" fill="${W.garis}"/>`).join('')}
    <path d="M30 230 H370 C370 306 322 352 262 362 V376 H138 V362 C78 352 30 306 30 230Z" ${g(W.biru)}/>
    <path d="M44 264 C52 280 348 280 356 264" ${garis(W.biruTua, 9)}/>
    <path d="M70 294 C80 316 96 330 116 340" ${garis('#B9D3FB', 11)}/>`,

  'ke sekolah': `
    <path d="M78 292 C78 250 322 250 322 292 V400 H78Z" ${g(W.merah)}/>
    ${lengan('M276 370 C318 360 342 318 346 274')}
    ${badan}
    <path d="M150 288 C140 320 138 360 142 400 M250 288 C260 320 262 360 258 400" ${garis(W.garis, 34)}/>
    <path d="M150 288 C140 320 138 360 142 400 M250 288 C260 320 262 360 258 400" ${garis(W.merah, 16)}/>
    <path d="M262 378 C318 364 340 322 346 274" ${garis(W.ungu, 34)}/>
    ${kepala({ mata: 'buka', mulut: 'tawa' })}
    ${kepalan(348, 244, 8)}
    ${percik(364, 190, 22, W.kuning, 0.72)}`,

  belajar: `
    <path d="M26 132 C76 104 148 106 200 140 C252 106 324 104 374 132 V334 C324 308 252 310 200 342 C148 310 76 308 26 334Z" ${g(W.ungu)}/>
    <path d="M50 116 C96 94 156 98 200 130 V318 C156 290 96 286 50 306Z" ${g(W.putih)}/>
    <path d="M350 116 C304 94 244 98 200 130 V318 C244 290 304 286 350 306Z" ${g(W.putih)}/>
    <path d="M82 148 C112 138 144 144 170 158 M82 188 C112 178 144 184 170 198 M82 228 C112 218 144 224 170 238" ${garis(W.abu, 11)}/>
    <path d="M230 158 C246 148 262 144 282 144 M230 198 C240 192 250 188 262 186" ${garis(W.abu, 11)}/>
    <g transform="rotate(34 300 190)">
      <path d="M278 78 H322 V254 L300 300 L278 254Z" ${g(W.kuning)}/>
      <path d="M278 78 V62 C278 46 322 46 322 62 V78Z" ${g(W.merah)}/>
      <path d="M278 254 H322 L300 300Z" ${g('#FFE3BF', 9)}/>
      <path d="M294 284 L300 298 L306 284Z" ${g(W.garis, 5)}/>
      <path d="M300 92 V240" ${garis(W.kuningTua, 9)}/>
    </g>`,

  pulang: `
    <path d="M286 84 V36 H326 V126" ${g(W.merahTua)}/>
    <path d="M154 186 V370 H354 V182 L258 90Z" ${g('#FFE9B8')}/>
    <path d="M132 202 L258 74 L374 196" ${garis(W.garis, 42)}/>
    <path d="M132 202 L258 74 L374 196" ${garis(W.merah, 22)}/>
    <path d="M264 370 V282 C264 246 326 246 326 282 V370Z" ${g(W.cokelat)}/>
    <circle cx="311" cy="322" r="6" fill="${W.kuning}"/>
    <rect x="226" y="162" width="64" height="58" rx="12" ${g(W.airMuda, 9)}/><path d="M258 164 V218 M228 191 H288" ${garis(W.garis, 7)}/>
    ${taruh(`${badan}${kepala({ mata: 'senyum', mulut: 'tawa' })}`, 0.58, 124, 256)}`,

  marah: `
    ${lengan('M126 372 C92 362 76 342 72 322')}${lengan('M274 372 C308 362 324 342 328 322')}
    ${badan}
    ${kepala({ mata: 'marah', mulut: 'geram' })}
    <ellipse cx="128" cy="220" rx="22" ry="14" fill="${W.merah}" opacity=".55"/><ellipse cx="272" cy="220" rx="22" ry="14" fill="${W.merah}" opacity=".55"/>
    ${kepalan(70, 306, -12)}${kepalan(330, 306, 12)}
    <path d="M52 84 C34 84 30 62 46 56 C44 36 74 32 80 48 C98 44 104 68 90 76 C86 86 66 90 52 84Z" ${g(W.putih, 9)}/>
    <path d="M348 84 C366 84 370 62 354 56 C356 36 326 32 320 48 C302 44 296 68 310 76 C314 86 334 90 348 84Z" ${g(W.putih, 9)}/>`,

  takut: `
    ${badan}
    ${kepala({ mata: 'takut', mulut: 'gemetar' })}
    ${lengan('M104 392 C92 350 104 310 126 288')}${lengan('M296 392 C308 350 296 310 274 288')}
    ${kepalan(136, 262, 28)}${kepalan(264, 262, -28)}
    ${tetes(330, 92, 0.72)}
    <path d="M44 150 q-14 16 0 32 q14 16 0 32 M356 166 q14 16 0 32 q-14 16 0 32" ${garis(W.garis, 20)}/>
    <path d="M44 150 q-14 16 0 32 q14 16 0 32 M356 166 q14 16 0 32 q-14 16 0 32" ${garis('#fff', 9)}/>`,

  bingung: `
    <g transform="translate(-16 14)">
      ${badan}
      ${kepala({ mata: 'bingung', mulut: 'miring' })}
      ${lengan('M290 388 C286 350 270 326 250 312')}
      ${kepalan(234, 284, -24)}
    </g>
    <path d="M306 74 C306 34 376 32 376 76 C376 106 342 106 342 138" ${garis(W.garis, 40)}/>
    <circle cx="342" cy="176" r="21" fill="${W.garis}"/>
    <path d="M306 74 C306 34 376 32 376 76 C376 106 342 106 342 138" ${garis(W.kuning, 20)}/>
    <circle cx="342" cy="176" r="11" fill="${W.kuning}"/>`,

  capek: `
    ${badan}
    ${kepala({ mata: 'pejam', mulut: 'menguap' })}
    <path d="M136 156 Q152 150 168 144 M264 156 Q248 150 232 144" ${garis(W.garis, 8)}/>
    ${lengan('M296 390 C302 350 284 318 262 298')}
    ${kepalan(244, 272, -30)}
    ${tetes(92, 120, 0.8)}
    <path d="M338 128 C320 128 314 108 330 102 C330 84 356 82 362 98 C378 96 382 118 368 124 C360 130 348 130 338 128Z" ${g(W.putih, 9)}/>
    <circle cx="312" cy="154" r="9" ${g(W.putih, 7)}/>`,

  bosan: `
    ${badan}
    <g transform="rotate(-9 200 276)">${kepala({ mata: 'melirik', mulut: 'datar' })}</g>
    ${lengan('M58 384 C66 344 84 316 104 300')}
    ${kepalan(116, 268, 22)}
    <rect x="6" y="376" width="388" height="40" rx="10" ${g(W.cokelat)}/>
    <rect x="276" y="32" width="122" height="72" rx="34" ${g(W.putih)}/>
    <circle cx="308" cy="68" r="8.5" fill="${W.garis}"/><circle cx="337" cy="68" r="8.5" fill="${W.garis}"/><circle cx="366" cy="68" r="8.5" fill="${W.garis}"/>`,

  tenang: `
    ${badan}
    ${kepala({ mata: 'pejam', mulut: 'senyum' })}
    ${lengan('M116 392 C124 372 140 360 160 352')}${lengan('M284 392 C276 372 260 360 240 352')}
    ${kepalan(178, 340, 62)}${kepalan(222, 340, -62)}
    ${hati(58, 92, 0.72)}${hati(346, 76, 0.56, W.kuning)}`,

  selesai: `
    ${[1, -1].map((a) => `<g transform="${a < 0 ? 'translate(400 0) scale(-1 1)' : ''}">
      <path d="M96 376 L292 66" ${garis(W.garis, 30)}/>
      <path d="M96 376 L292 66" ${garis(W.cokelat, 11)}/>
      <g transform="translate(286 60) rotate(32.3)">
        <path d="M0 0 C30 -22 62 20 104 -4 V128 C62 152 30 110 0 132Z" ${g(W.putih)}/>
        <path d="M2 2 C12 -6 22 -6 35 -2 V41 C22 38 12 38 2 46Z M69 8 C82 8 92 4 102 -1 V42 C92 48 82 52 69 52Z M35 41 C48 46 58 51 69 52 V96 C58 95 48 90 35 85Z M2 90 C12 82 22 82 35 85 V125 C22 121 12 122 2 129Z M69 96 C82 96 92 92 102 86 V126 C92 132 82 135 69 136Z" fill="${W.garis}"/>
        <path d="M0 0 C30 -22 62 20 104 -4 V128 C62 152 30 110 0 132Z" ${garis()}/>
      </g>
    </g>`).join('')}
    ${percik(200, 62, 0, W.kuning, 0.9)}`,

  'Saya ingin ditemani': `
    ${taruh(teman({ mata: 'senyum', mulut: 'tawa' }), 0.66, 286, 212)}
    ${taruh(`${badan}${kepala({ mata: 'buka', mulut: 'bicara' })}`, 0.66, 126, 222)}
    ${hati(206, 62, 0.86)}`,

  'Saya butuh istirahat': `
    <path d="M12 196 C4 150 36 130 72 138 H176 C212 130 236 156 228 200 V318 H20Z" ${g(W.putih)}/>
    <path d="M36 180 Q34 158 56 154" ${garis(W.abuMuda, 11)}/>
    <g transform="translate(140 222) rotate(-72) scale(.66) translate(-200 -168)">${kepala({ mata: 'pejam', mulut: 'senyum' })}</g>
    <path d="M196 322 C190 236 236 196 290 206 C346 214 386 260 388 322Z" ${g(W.biru)}/>
    <path d="M196 322 C190 236 220 204 262 204 C244 236 236 276 242 322Z" ${g(W.putih)}/>
    <rect x="6" y="310" width="388" height="46" rx="16" ${g(W.cokelat)}/>
    <path d="M36 356 V384 M364 356 V384" ${garis(W.garis, 26)}/>
    ${zzz(276, 122)}`,

  'Tolong bantu saya': `
    ${taruh(tanganTerulur(W.ungu, W.kuning), 0.8, 140, 274, 138)}
    ${taruh(tanganTerulur(W.kuning, W.ungu), 0.8, 256, 144, -42)}
    ${hati(88, 86, 1)}`,
};
