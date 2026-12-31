import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_colors.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/constants/card_role_colors.dart';
import 'package:inkusense/widgets/teman_logo.dart';

import '../support/board_page.dart';
import '../support/fake_auth.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// Tampilan Teman Bicara (`docs/DESAIN_TEMAN_BICARA.md`).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('palet', () {
    test('warna utama jauh dari biru InkuSense', () {
      const old = [Color(0xFF2C74E3), Color(0xFF3B82F6), Color(0xFF1565C0)];
      for (final color in [AppColors.primary, AppColors.accent]) {
        for (final blue in old) {
          final gap = (HSVColor.fromColor(color).hue -
                  HSVColor.fromColor(blue).hue)
              .abs();
          expect(min(gap, 360 - gap), greaterThan(30));
        }
      }
      expect(CardRoleColors.light.action, AppColors.primary);
    });

    test('teks terbaca: kontras minimal 4,5:1', () {
      for (final (name, text, behind) in [
        ('tombol utama', Colors.white, AppColors.primary),
        ('tombol kuning', AppColors.textPrimary, AppColors.accent),
        ('teks di latar', AppColors.textPrimary, AppColors.background),
        ('teks kedua di latar', AppColors.textSecondary, AppColors.background),
        ('judul di latar', AppColors.primary, AppColors.background),
      ]) {
        expect(_contrast(text, behind), greaterThanOrEqualTo(4.5),
            reason: name);
      }
    });

    test('garis tepi tombol terlihat: kontras minimal 3:1', () {
      for (final behind in [AppColors.surface, AppColors.background]) {
        expect(_contrast(AppColors.outline, behind), greaterThanOrEqualTo(3));
      }
    });
  });

  test('font Nunito dan lisensinya ikut di aplikasi', () async {
    for (final file in ['Regular.ttf', 'Bold.ttf', 'ExtraBold.ttf']) {
      final data = await rootBundle.load('assets/fonts/Nunito-$file');
      expect(data.lengthInBytes, greaterThan(100000), reason: file);
    }
    expect(await rootBundle.loadString('assets/fonts/OFL.txt'),
        contains('SIL Open Font License'));
    expect(File('pubspec.yaml').readAsStringSync(), contains('family: Nunito'));
  });

  group('SimbolKu', () {
    setUp(startBoardBackend);
    tearDown(stopSupabase);

    testWidgets('memakai logo, latar, dan huruf Teman Bicara', (tester) async {
      await openBoard(tester);
      expect(find.byType(TemanLogo), findsOneWidget);
      expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          AppColors.background);
      final texts = tester.widgetList<RichText>(find.descendant(
        of: find.byType(Scaffold),
        matching: find.byWidgetPredicate((w) =>
            w is RichText && w.text.toPlainText().contains(RegExp('[a-z]'))),
      ));
      expect(texts, isNotEmpty);
      for (final text in texts) {
        expect(text.text.style!.fontFamily, appFontFamily,
            reason: text.text.toPlainText());
      }
    });
  });
}
