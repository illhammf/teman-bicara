// Membuat SVG dan PNG semua gambar. Cara pakai ada di README.md.
import { Resvg } from '@resvg/resvg-js';
import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { kartu, tanpaTokoh } from './kartu.mjs';
import { logo } from './logo.mjs';

const [, , folderPng, folderSvg] = process.argv;

// Kotak terkecil yang memuat gambar beserta tepinya: [x, y, sisi].
function kotak(isi) {
  const b = new Resvg(
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400">${isi}</svg>`,
  ).getBBox();
  const atas = Math.max(b.y, -8), bawah = Math.min(b.y + b.height, 400);
  const sisi = Math.max(b.width, bawah - atas) + 36;
  return [b.x + b.width / 2 - sisi / 2, (atas + bawah) / 2 - sisi / 2, sisi]
    .map((v) => Math.round(v * 10) / 10);
}

// Tepi putih membulat di sekeliling gambar, seperti stiker, supaya gambar
// tetap menonjol di semua warna kartu.
const stiker = (isi, { penuh = false, tepi = 8 } = {}) => {
  const [x, y, sisi] = penuh ? kotak(isi) : [-14, -14, 428];
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${x} ${y} ${sisi} ${sisi}">
<defs><filter id="tepi" x="-40" y="-40" width="480" height="480" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">
<feGaussianBlur in="SourceAlpha" stdDeviation="${tepi}"/>
<feComponentTransfer result="luar"><feFuncA type="linear" slope="26" intercept="-2.6"/></feComponentTransfer>
<feFlood flood-color="#fff"/><feComposite in2="luar" operator="in" result="putih"/>
<feMerge><feMergeNode in="putih"/><feMergeNode in="SourceGraphic"/></feMerge>
</filter><clipPath id="kanvas"><rect x="-8" y="-8" width="416" height="408"/></clipPath></defs>
<g filter="url(#tepi)"><g clip-path="url(#kanvas)">${isi}</g></g></svg>`;
};

export const berkas = (label) => label.toLowerCase().replaceAll(' ', '_');

function simpan(folder, nama, svg, lebar) {
  if (folderSvg) {
    mkdirSync(join(folderSvg, folder), { recursive: true });
    writeFileSync(join(folderSvg, folder, `${nama}.svg`), svg);
  }
  mkdirSync(join(folderPng, folder), { recursive: true });
  const png = new Resvg(svg, { fitTo: { mode: 'width', value: lebar } }).render().asPng();
  writeFileSync(join(folderPng, folder, `${nama}.png`), png);
}

for (const [label, isi] of Object.entries(kartu)) simpan('kartu', berkas(label), stiker(isi, { penuh: tanpaTokoh.has(label) }), 384);
simpan('.', 'logo_teman_bicara', stiker(logo, { penuh: true }), 512);
