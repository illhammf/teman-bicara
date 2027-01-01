import 'package:flutter/material.dart';

/// Warna Teman Bicara yang sama di tema terang dan gelap
/// (`docs/DESAIN_TEMAN_BICARA.md`). Yang ikut tema ada di [TemanColors].
class AppColors {
  /// Latar tombol utama dan tab terpilih. Teks di atasnya putih.
  static const Color primary = Color(0xFF6C4CE0);

  /// Latar tombol kedua dan hiasan. Teks di atasnya [ink], bukan putih.
  static const Color accent = Color(0xFFFFC83D);

  /// Teks dan ikon di atas warna cerah yang tidak ikut tema: kuning, warna
  /// fitur, dan warna kartu.
  static const Color ink = Color(0xFF2A2238);

  /// Latar tombol dan pesan. Teks di atasnya putih.
  static const Color danger = Color(0xFFC22C2C);
  static const Color success = Color(0xFF2B7A3D);
  static const Color warning = Color(0xFF9E5500);
}

/// Warna yang berbeda di tema terang dan gelap. Kontras keduanya dijaga
/// `test/app/look_test.dart`.
///
/// Dipakai lewat `context.colors`.
@immutable
class TemanColors extends ThemeExtension<TemanColors> {
  const TemanColors({
    required this.background,
    required this.surface,
    required this.primarySoft,
    required this.accentSoft,
    required this.outline,
    required this.line,
    required this.textPrimary,
    required this.textSecondary,
    required this.brand,
    required this.danger,
    required this.dangerSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
  });

  static const light = TemanColors(
    background: Color(0xFFFFF8EC),
    surface: Colors.white,
    primarySoft: Color(0xFFEDE8FD),
    accentSoft: Color(0xFFFFEFC2),
    outline: Color(0xFF8B7FB5),
    line: Color(0xFFF0E3CC),
    textPrimary: AppColors.ink,
    textSecondary: Color(0xFF645C78),
    brand: AppColors.primary,
    danger: AppColors.danger,
    dangerSoft: Color(0xFFFDE7E4),
    success: AppColors.success,
    successSoft: Color(0xFFE3F5DF),
    warning: AppColors.warning,
  );

  static const dark = TemanColors(
    background: Color(0xFF1B1629),
    surface: Color(0xFF2A2340),
    primarySoft: Color(0xFF3D3264),
    accentSoft: Color(0xFF4A3A16),
    outline: Color(0xFF9388BC),
    line: Color(0xFF40365C),
    textPrimary: Color(0xFFF7F2FF),
    textSecondary: Color(0xFFC3B9DA),
    brand: Color(0xFFC3B3FF),
    danger: Color(0xFFFFA79D),
    dangerSoft: Color(0xFF52262B),
    success: Color(0xFF93DFA0),
    successSoft: Color(0xFF23452D),
    warning: Color(0xFFFFC683),
  );

  final Color background;

  /// Kartu, kotak isian, dialog, dan balon bicara.
  final Color surface;

  /// Latar ungu untuk kelompok kecil di atas [surface].
  final Color primarySoft;

  /// Latar kuning untuk catatan dan petunjuk.
  final Color accentSoft;

  /// Garis tepi tombol dan kotak isian.
  final Color outline;

  /// Tepi dan alas kartu. Hanya hiasan, jadi boleh samar.
  final Color line;

  final Color textPrimary;
  final Color textSecondary;

  /// Ungu untuk teks, ikon, dan garis. Untuk latar, [AppColors.primary].
  final Color brand;

  /// Teks dan ikon pesan. Untuk latar tombol, warna di [AppColors].
  final Color danger;
  final Color dangerSoft;
  final Color success;
  final Color successSoft;
  final Color warning;

  @override
  TemanColors copyWith() => this;

  @override
  TemanColors lerp(TemanColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return TemanColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      primarySoft: mix(primarySoft, other.primarySoft),
      accentSoft: mix(accentSoft, other.accentSoft),
      outline: mix(outline, other.outline),
      line: mix(line, other.line),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      brand: mix(brand, other.brand),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      warning: mix(warning, other.warning),
    );
  }
}

extension TemanColorsContext on BuildContext {
  TemanColors get colors =>
      Theme.of(this).extension<TemanColors>() ?? TemanColors.light;
}
