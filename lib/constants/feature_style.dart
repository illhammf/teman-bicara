import 'package:flutter/material.dart';

/// Gambar, warna, dan penjelasan singkat tiap fitur. Dipakai Beranda, Riwayat,
/// dan InformasiKu supaya satu fitur selalu tampil sama.
enum FeatureStyle {
  simbolKu('SimbolKu', 'simbol', Color(0xFFCDBFFA), 'Bicara lewat gambar'),
  isyaratKu('IsyaratKu', 'isyarat', Color(0xFF66DAC6), 'Baca bahasa isyarat'),
  captionKu('CaptionKu', 'caption', Color(0xFFFFBC66), 'Ubah suara jadi teks'),
  ekspresiKu('EkspresiKu', 'ekspresi', Color(0xFF92C0FF), 'Ubah teks jadi suara'),
  ingatKu('IngatKu', 'ingat', Color(0xFFC2ED78), 'Kenali nama benda'),
  jadwalKu('JadwalKu', 'jadwal', Color(0xFFFFDF85), 'Pengingat kegiatan harian');

  const FeatureStyle(this.title, this._picture, this.color, this.tagline);

  final String title;
  final String _picture;

  /// Latar gambar dan label. Teks di atasnya `AppColors.textPrimary`.
  final Color color;
  final String tagline;

  String get picture => 'assets/images/fitur/$_picture.png';

  /// Null untuk nama yang tidak dikenal, misalnya data dari versi lain.
  static FeatureStyle? of(String title) {
    for (final feature in values) {
      if (feature.title == title) return feature;
    }
    return null;
  }
}
