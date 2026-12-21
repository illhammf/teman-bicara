import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/card_role_colors.dart';
import 'package:inkusense/main.dart';
import 'package:inkusense/models/simbol_model.dart';
import 'package:inkusense/utils/card_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/seed_board.dart';

/// Rumus kontras WCAG 2.x.
double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// Jarak warna menurut penglihatan (CIE76 di ruang Lab). Sekitar 2 = nyaris
/// tidak terlihat bedanya.
double distance(Color a, Color b) {
  List<double> lab(Color color) {
    double linear(double c) =>
        c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();
    double f(double t) =>
        t > 0.008856 ? pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;
    final r = linear(color.r), g = linear(color.g), b = linear(color.b);
    final x = f((0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047);
    final y = f(0.2126 * r + 0.7152 * g + 0.0722 * b);
    final z = f((0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883);
    return [116 * y - 16, 500 * (x - y), 200 * (y - z)];
  }

  final p = lab(a), q = lab(b);
  return sqrt([for (var i = 0; i < 3; i++) pow(p[i] - q[i], 2)]
      .fold<double>(0, (sum, v) => sum + v));
}

void main() {
  const colors = CardRoleColors.light;

  test('rumus kontras dan jarak benar', () {
    expect(contrast(Colors.black, Colors.white), closeTo(21, 0.01));
    expect(distance(Colors.black, Colors.white), closeTo(100, 0.1));
  });

  test('teks terbaca di semua warna: kontras minimal 4,5:1', () {
    for (final role in CardRole.values) {
      expect(contrast(colors.label, colors.background(role)),
          greaterThanOrEqualTo(4.5),
          reason: role.name);
    }
    expect(contrast(colors.onAction, colors.action), greaterThanOrEqualTo(4.5));
    expect(contrast(colors.label, Colors.white), greaterThanOrEqualTo(4.5));
  });

  test('kelima peran berbeda jelas, dan hanya satu yang biru', () {
    for (final a in CardRole.values) {
      for (final b in CardRole.values.where((b) => b.index > a.index)) {
        expect(distance(colors.background(a), colors.background(b)),
            greaterThan(40),
            reason: '${a.name} dan ${b.name}');
      }
    }
    final blue = CardRole.values.where((role) {
      final hue = HSLColor.fromColor(colors.background(role)).hue;
      return hue >= 180 && hue <= 270;
    });
    expect(blue, [CardRole.orang]);
  });

  testWidgets('warna kartu terdaftar di tema aplikasi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const InkuSenseApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme!.extension<CardRoleColors>(), same(colors));
    await tester.pumpAndSettle();
  });

  testWidgets('tanpa tema aplikasi memakai warna bawaan', (tester) async {
    late CardRoleColors found;
    await tester.pumpWidget(Builder(builder: (context) {
      found = CardRoleColors.of(context);
      return const SizedBox();
    }));
    expect(found, same(colors));
  });

  group('ikon', () {
    BoardCard card(String label, {String? iconName}) => BoardCard(
          id: label,
          type: CardType.word,
          label: label,
          role: CardRole.benda,
          iconName: iconName,
        );

    test('setiap kartu seed punya ikon sesuai daftar yang disetujui', () {
      const approved = {
        // Dari icon_name di seed.
        'makan': Icons.restaurant_outlined,
        'minum': Icons.local_drink_outlined,
        'bermain': Icons.toys_outlined,
        'tidur': Icons.nights_stay_outlined,
        'senang': Icons.sentiment_satisfied_outlined,
        'sedih': Icons.sentiment_dissatisfied_outlined,
        'tolong': Icons.help_outline,
        'sakit': Icons.local_hospital_outlined,
        'bangun': Icons.wb_sunny_outlined,
        'sarapan': Icons.restaurant_outlined,
        'ke sekolah': Icons.school_outlined,
        'belajar': Icons.menu_book_outlined,
        'marah': Icons.mood_bad_outlined,
        // Pemetaan lokal per label (23 kartu).
        'toilet': Icons.wc_outlined,
        'mandi': Icons.shower_outlined,
        'lapar': Icons.ramen_dining_outlined,
        'pipis': Icons.water_drop_outlined,
        'BAB': Icons.airline_seat_recline_normal_outlined,
        'cuci tangan': Icons.clean_hands_outlined,
        'sikat gigi': Icons.brush_outlined,
        'ganti baju': Icons.checkroom_outlined,
        'istirahat': Icons.weekend_outlined,
        'berpakaian': Icons.dry_cleaning_outlined,
        'pulang': Icons.home_outlined,
        'takut': Icons.sentiment_very_dissatisfied_outlined,
        'bingung': Icons.psychology_alt_outlined,
        'capek': Icons.battery_1_bar_outlined,
        'bosan': Icons.sentiment_neutral_outlined,
        'tenang': Icons.self_improvement_outlined,
        'selesai': Icons.check_circle_outline,
        'saya': Icons.person_outlined,
        'mau': Icons.pan_tool_alt_outlined,
        'merasa': Icons.favorite_border,
        'Saya ingin ditemani': Icons.people_outline,
        'Saya butuh istirahat': Icons.weekend_outlined,
        'Tolong bantu saya': Icons.volunteer_activism_outlined,
      };
      final actual = {
        for (final row in seedRows()['communication_cards']!)
          row['label'] as String: cardIcon(BoardCard.fromRow(row)!),
      };
      expect(actual, approved);
    });

    test('icon_name yang dikenal menang atas label', () {
      expect(cardIcon(card('toilet', iconName: 'school_outlined')),
          Icons.school_outlined);
    });

    test('icon_name yang tidak dikenal jatuh ke label', () {
      expect(cardIcon(card('toilet', iconName: 'tidak_ada')),
          Icons.wc_outlined);
      expect(cardIcon(card('Toilet')), Icons.wc_outlined);
    });

    test('kartu yang tidak dikenal sama sekali tetap punya ikon', () {
      expect(cardIcon(card('naga')), Icons.category_outlined);
    });

    test('ikon dari daftar label juga bisa dipakai lewat icon_name', () {
      expect(cardIcon(card('naga', iconName: 'shower_outlined')),
          Icons.shower_outlined);
    });
  });
}
