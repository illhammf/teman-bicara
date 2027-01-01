// Membuat SVG dan PNG semua gambar. Cara pakai ada di README.md.
import { Resvg } from '@resvg/resvg-js';
import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { kartu, tanpaTokoh } from './kartu.mjs';
import { logo, maskot, maskotTidur, maskotCemas } from './logo.mjs';
import { fitur } from './fitur.mjs';
import { adegan } from './adegan.mjs';

const [, , folderPng, folderSvg, folderAndroid] = process.argv;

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
const stiker = (isi, { penuh = false, tepi = 8, bingkai } = {}) => {
  const [x, y, lebar, tinggi = lebar] = bingkai ?? (penuh ? kotak(isi) : [-14, -14, 428]);
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${x} ${y} ${lebar} ${tinggi}">
<defs><filter id="tepi" x="-40" y="-40" width="${bingkai ? lebar + 80 : 480}" height="${bingkai ? tinggi + 80 : 480}" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">
<feGaussianBlur in="SourceAlpha" stdDeviation="${tepi}"/>
<feComponentTransfer result="luar"><feFuncA type="linear" slope="26" intercept="-2.6"/></feComponentTransfer>
<feFlood flood-color="#fff"/><feComposite in2="luar" operator="in" result="putih"/>
<feMerge><feMergeNode in="putih"/><feMergeNode in="SourceGraphic"/></feMerge>
</filter><clipPath id="kanvas"><rect x="${bingkai ? x : -8}" y="${bingkai ? y : -8}" width="${bingkai ? lebar : 416}" height="${bingkai ? tinggi : 408}"/></clipPath></defs>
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

// Kanvas sama untuk semua bagian maskot, supaya pas saat ditumpuk.
const kanvasMaskot = [4, 32, 396, 364];
for (const [nama, isi] of Object.entries(maskot)) simpan('maskot', nama, stiker(isi, { bingkai: kanvasMaskot }), 512);
simpan('maskot', 'tidur', stiker(maskotTidur, { penuh: true }), 512);
simpan('maskot', 'cemas', stiker(maskotCemas, { penuh: true }), 512);
for (const [nama, isi] of Object.entries(fitur)) simpan('fitur', nama, stiker(isi, { penuh: true }), 384);
Object.entries(adegan).forEach(([nama, isi]) =>
  simpan('perkenalan', nama, stiker(isi, { bingkai: [-14, -14, 628, 508] }), 1080));

// Ikon aplikasi Android: bentuk lama (kotak penuh) dan bentuk adaptif, yang
// dipotong sendiri oleh HP. Bagian penting berada di lingkaran tengah.
if (folderAndroid) {
  const tepiSvg = stiker(logo, { penuh: true });
  const isi = tepiSvg.replace('<svg ', '<svg x="X" y="Y" width="L" height="L" ');
  const ikon = (latar, sisi) => {
    const awal = (100 - sisi) / 2;
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">${latar}${
      isi.replace('"X"', `"${awal}"`).replace('"Y"', `"${awal}"`).replaceAll('"L"', `"${sisi}"`)}</svg>`;
  };
  const biasa = ikon('<rect width="100" height="100" rx="22" fill="#6C4CE0"/>', 78);
  const adaptif = ikon('', 52);
  for (const [layar, skala] of Object.entries({ mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 })) {
    const png = (svg, lebar) => new Resvg(svg, { fitTo: { mode: 'width', value: lebar } }).render().asPng();
    const folder = join(folderAndroid, `mipmap-${layar}`);
    writeFileSync(join(folder, 'ic_launcher.png'), png(biasa, 48 * skala));
    writeFileSync(join(folder, 'ic_launcher_foreground.png'), png(adaptif, 108 * skala));
  }
}
