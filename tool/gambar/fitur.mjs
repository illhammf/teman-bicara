// Gambar enam menu di Beranda dan dua mode IngatKu. Kanvas 400×400.
import { W, g, garis } from './palet.mjs';
import { percik } from './tokoh.mjs';
import { kartu, gabung, jari } from './kartu.mjs';

// Kartu papan bicara kecil, berpusat di 0,0.
const kartuKecil = (x, y, putar, warna, isi, skala, dx, dy) => `
  <g transform="translate(${x} ${y}) rotate(${putar})">
    <rect x="-92" y="-116" width="184" height="232" rx="30" ${g(warna)}/>
    <g transform="translate(${dx} ${dy}) scale(${skala}) translate(-200 -200)">${isi}</g>
    <path d="M-40 88 H40" ${garis(W.garis, 13)}/>
  </g>`;

export const fitur = {
  simbol: `
    ${kartuKecil(128, 190, -11, '#92C0FF', kartu.saya, .4, 0, -22)}
    ${kartuKecil(272, 214, 9, '#C2ED78', kartu.makan, .44, 4, -20)}`,

  isyarat: `
    <g transform="rotate(8 200 220)">
      ${gabung(W.kulit, [
        jari(128, 92, 150, -9), jari(172, 58, 180, -3), jari(216, 66, 176, 3), jari(258, 98, 146, 10),
        'M112 226 C112 214 282 214 282 226 L284 306 C284 350 252 380 204 380 C160 380 132 356 118 322Z',
        'M128 318 L68 254 C50 234 76 208 98 226 L146 268Z',
      ])}
      <path d="M150 292 Q196 262 246 288 M150 322 Q176 300 204 302" ${garis(W.kulitTua, 8)}/>
    </g>
    ${percik(338, 118, 52)}${percik(62, 138, -56)}`,

  caption: `
    <path d="M236 42 H352 C374 42 388 56 388 78 V148 C388 170 374 184 352 184 H300 L258 222 L262 184 H236 C214 184 200 170 200 148 V78 C200 56 214 42 236 42Z" ${g(W.putih)}/>
    <path d="M238 86 H350 M238 118 H350 M238 150 H304" ${garis(W.ungu, 13)}/>
    <g transform="rotate(-24 140 240)">
      <path d="M118 262 H162 L154 384 H126Z" ${g(W.garis)}/>
      <path d="M128 282 L132 360" ${garis('#6A5F82', 7)}/>
      <circle cx="140" cy="186" r="70" ${g(W.abu)}/>
      <path d="M92 158 Q140 190 188 158 M78 196 Q140 232 202 196 M114 128 Q100 186 118 244 M166 128 Q180 186 162 244" ${garis('#8E90A6', 7)}/>
      <rect x="88" y="236" width="104" height="34" rx="14" ${g(W.merah)}/>
    </g>`,

  ekspresi: `
    <g transform="rotate(-14 190 210)">
      <path d="M132 250 L158 340 C162 354 198 352 196 336 L182 244Z" ${g(W.garis)}/>
      <path d="M58 162 H116 V262 H58 C40 262 32 250 32 234 V190 C32 174 40 162 58 162Z" ${g(W.kuning)}/>
      <path d="M116 156 C170 150 224 122 262 84 V340 C224 302 170 274 116 268Z" ${g(W.merah)}/>
      <path d="M138 182 C172 176 200 164 226 146" ${garis('#FFB0A3', 12)}/>
      <ellipse cx="266" cy="212" rx="34" ry="130" ${g(W.merahTua)}/>
      <ellipse cx="270" cy="212" rx="14" ry="46" ${g(W.kuning)}/>
    </g>
    <path d="M326 124 Q352 156 352 196 M356 84 Q394 132 392 196" ${garis(W.garis, 24)}/>
    <path d="M326 124 Q352 156 352 196 M356 84 Q394 132 392 196" ${garis(W.kuning, 13)}/>`,

  ingat: `
    <path d="M112 268 C60 270 28 236 34 196 C14 158 42 112 86 112 C96 66 152 42 196 66 C234 28 304 40 322 88 C368 92 392 138 372 178 C386 224 348 266 300 262 C270 294 220 294 196 272 C172 292 134 290 112 268Z" ${g(W.putih)}/>
    <circle cx="106" cy="322" r="25" ${g(W.putih)}/><circle cx="54" cy="368" r="14" ${g(W.putih, 9)}/>
    <path d="M204 118 C230 102 282 112 280 170 C278 216 246 244 224 240 C212 236 198 236 186 240 C162 244 130 216 128 170 C126 112 178 102 204 118Z" ${g(W.merah)}/>
    <path d="M152 156 Q154 138 170 134" ${garis('#FFB0A3', 11)}/>
    <path d="M204 118 Q202 96 212 80" ${garis(W.garis, 11)}/>
    <path d="M216 94 C222 70 250 66 266 74 C260 96 236 104 216 94Z" ${g(W.hijau, 9)}/>`,

  jadwal: `
    <path d="M110 330 L82 376 M290 330 L318 376" ${garis(W.garis, 30)}/><path d="M110 330 L82 376 M290 330 L318 376" ${garis(W.unguMuda, 12)}/>
    <path d="M58 138 C38 94 84 42 134 62 L142 70 L70 146Z" ${g(W.kuning)}/>
    <path d="M342 138 C362 94 316 42 266 62 L258 70 L330 146Z" ${g(W.kuning)}/>
    <path d="M200 74 V44 M176 40 H224" ${garis(W.garis, 15)}/>
    <circle cx="200" cy="220" r="136" ${g(W.ungu)}/>
    <circle cx="200" cy="220" r="98" ${g(W.putih, 8)}/>
    <path d="M200 142 V154 M200 286 V298 M122 220 H134 M266 220 H278" ${garis(W.garis, 9)}/>
    <path d="M200 220 V168 M200 220 L240 242" ${garis(W.garis, 14)}/>
    <circle cx="200" cy="220" r="11" ${g(W.merah, 6)}/>
    <path d="M92 168 Q108 134 138 118" ${garis(W.unguMuda, 13)}/>`,

  belajar: `
    <path d="M200 120 C160 84 96 78 44 92 C34 95 30 101 30 110 V312 C30 324 38 329 48 327 C104 316 160 324 200 354 C240 324 296 316 352 327 C362 329 370 324 370 312 V110 C370 101 366 95 356 92 C304 78 240 84 200 120Z" ${g(W.ungu)}/>
    <path d="M200 120 C164 92 112 88 62 98 V296 C112 288 164 298 200 326Z" ${g(W.putih, 8)}/>
    <path d="M200 120 C236 92 288 88 338 98 V296 C288 288 236 298 200 326Z" ${g(W.putih, 8)}/>
    <path d="M90 144 Q130 138 170 154 M90 184 Q130 178 170 194 M90 224 Q116 220 142 226" ${garis(W.abu, 11)}/>
    <path d="M268 138 L282 170 L316 173 L290 196 L298 230 L268 212 L238 230 L246 196 L220 173 L254 170Z" ${g(W.kuning, 9)}/>`,

  latihan: `
    <rect x="62" y="44" width="230" height="308" rx="28" ${g(W.putih)}/>
    <rect x="122" y="22" width="110" height="48" rx="18" ${g(W.merah)}/>
    ${[126, 200, 274].map((y, i) => `<circle cx="112" cy="${y}" r="22" ${g(i < 2 ? W.hijau : W.abuMuda, 8)}/><path d="M156 ${y} H${[252, 236, 212][i]}" ${garis(W.abu, 12)}/>`).join('')}
    <path d="M102 126 l8 9 l14 -17 M102 200 l8 9 l14 -17" ${garis('#fff', 7)}/>
    <g transform="translate(286 262) rotate(36)">
      <path d="M-26 -132 H26 V70 L0 116 L-26 70Z" ${g(W.kuning)}/>
      <path d="M-26 70 L0 116 L26 70 Q13 60 0 70 Q-13 60 -26 70Z" ${g(W.kulit, 8)}/>
      <path d="M-7 103 L0 116 L7 103Z" fill="${W.garis}"/>
      <rect x="-26" y="-150" width="52" height="34" rx="12" ${g(W.merah)}/>
      <path d="M-4 -98 V50" ${garis(W.kuningTua, 9)}/>
    </g>`,
};
