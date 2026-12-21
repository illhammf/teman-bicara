import 'package:flutter/material.dart';

import '../models/simbol_model.dart';

/// Warna papan bicara per peran kata. Database hanya menyimpan nama perannya
/// (`color_role`), jadi warna diganti cukup di [light].
///
/// Syarat, dijaga `test/simbolku/card_style_test.dart`: kontras teks minimal
/// 4,5:1, dan kelima peran berbeda jelas satu sama lain.
class CardRoleColors extends ThemeExtension<CardRoleColors> {
  const CardRoleColors({
    required this.orang,
    required this.aksi,
    required this.perasaan,
    required this.sosial,
    required this.benda,
    required this.label,
    required this.action,
    required this.onAction,
  });

  static const light = CardRoleColors(
    orang: Color(0xFF8AB8FF), // biru
    aksi: Color(0xFFBCE55C), // hijau
    perasaan: Color(0xFFFFAB4A), // oranye
    sosial: Color(0xFF3FCFB4), // toska
    benda: Color(0xFFE6E0D8), // krem
    label: Color(0xFF1A1A1A),
    action: Color(0xFF1565C0),
    onAction: Colors.white,
  );

  final Color orang;
  final Color aksi;
  final Color perasaan;
  final Color sosial;
  final Color benda;

  /// Teks dan ikon di atas semua warna peran.
  final Color label;

  /// Tombol Ucapkan dan tab terpilih.
  final Color action;
  final Color onAction;

  static CardRoleColors of(BuildContext context) =>
      Theme.of(context).extension<CardRoleColors>() ?? light;

  Color background(CardRole role) => switch (role) {
        CardRole.orang => orang,
        CardRole.aksi => aksi,
        CardRole.perasaan => perasaan,
        CardRole.sosial => sosial,
        CardRole.benda => benda,
      };

  // Hanya ada satu tema, jadi tidak ada nilai yang perlu disalin atau dicampur.
  @override
  CardRoleColors copyWith() => this;

  @override
  CardRoleColors lerp(CardRoleColors? other, double t) =>
      t < 0.5 ? this : other ?? this;
}
