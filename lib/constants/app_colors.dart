import 'package:flutter/material.dart';

/// Palet Teman Bicara (`docs/DESAIN_TEMAN_BICARA.md`). Kontrasnya dijaga
/// `test/app/look_test.dart`.
class AppColors {
  /// Tombol utama, tab terpilih, dan judul.
  static const Color primary = Color(0xFF6C4CE0);

  /// Tombol kedua dan hiasan. Teks di atasnya [textPrimary], bukan putih.
  static const Color accent = Color(0xFFFFC83D);

  static const Color background = Color(0xFFFFF8EC);
  static const Color surface = Colors.white;

  /// Latar ungu muda untuk kelompok kecil di atas [surface].
  static const Color primarySoft = Color(0xFFEDE8FD);

  /// Garis tepi tombol dan kotak.
  static const Color outline = Color(0xFF8B7FB5);

  static const Color textPrimary = Color(0xFF2A2238);
  static const Color textSecondary = Color(0xFF645C78);
  static const Color danger = Color(0xFFE53E3E);
  static const Color warning = Color(0xFFED8936);
}
