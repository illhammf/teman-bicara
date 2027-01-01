import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_colors.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/constants/card_role_colors.dart';
import 'package:inkusense/constants/feature_style.dart';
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

    test('teks di tombol terbaca: kontras minimal 4,5:1', () {
      for (final (name, text, behind) in [
        ('utama', Colors.white, AppColors.primary),
        ('kuning', AppColors.ink, AppColors.accent),
        ('hapus', Colors.white, AppColors.danger),
        ('berhasil', Colors.white, AppColors.success),
        ('peringatan', Colors.white, AppColors.warning),
      ]) {
        expect(_contrast(text, behind), greaterThanOrEqualTo(4.5),
            reason: name);
      }
    });

    for (final (theme, c) in [
      ('terang', TemanColors.light),
      ('gelap', TemanColors.dark),
    ]) {
      test('tema $theme: teks terbaca, kontras minimal 4,5:1', () {
        for (final (behindName, behind) in [
          ('latar', c.background),
          ('kartu', c.surface),
          ('ungu lembut', c.primarySoft),
        ]) {
          for (final (name, text) in [
            ('teks', c.textPrimary),
            ('teks kedua', c.textSecondary),
            ('ungu', c.brand),
          ]) {
            expect(_contrast(text, behind), greaterThanOrEqualTo(4.5),
                reason: '$name di $behindName');
          }
        }
        for (final (name, text, behind) in [
          ('gagal', c.danger, c.dangerSoft),
          ('berhasil', c.success, c.successSoft),
          ('peringatan', c.warning, c.accentSoft),
          ('catatan', c.textPrimary, c.accentSoft),
        ]) {
          expect(_contrast(text, behind), greaterThanOrEqualTo(4.5),
              reason: name);
        }
      });

      test('tema $theme: garis tepi tombol terlihat, kontras minimal 3:1', () {
        for (final behind in [c.surface, c.background]) {
          expect(_contrast(c.outline, behind), greaterThanOrEqualTo(3));
        }
      });
    }
  });

  group('fitur', () {
    test('teks terbaca di atas semua warna fitur', () {
      for (final feature in FeatureStyle.values) {
        expect(_contrast(AppColors.ink, feature.color),
            greaterThanOrEqualTo(4.5),
            reason: feature.title);
      }
    });

    test('setiap fitur punya warna dan gambar sendiri', () {
      final features = FeatureStyle.values;
      expect(features.map((f) => f.color).toSet(), hasLength(features.length));
      for (final feature in features) {
        expect(File(feature.picture).existsSync(), isTrue,
            reason: feature.picture);
        expect(FeatureStyle.of(feature.title), feature);
      }
      expect(FeatureStyle.of('Lainnya'), isNull);
    });
  });

  test('tidak ada warna InkuSense atau warna bawaan Material di layar', () {
    final old = RegExp(
      r'0xFF(2C74E3|3B82F6|1A3A8C|4C4DDC|0F174A|F9F9F9)'
      r'|Colors\.(blue|grey|orange|pink|red)\b|GoogleFonts',
      caseSensitive: false,
    );
    final users = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            old.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(users, isEmpty);
  });

  test('ikon dan layar pembuka Android memakai ungu Teman Bicara', () {
    const res = 'android/app/src/main/res';
    String read(String path) => File('$res/$path').readAsStringSync();
    final hex = AppColors.primary.toARGB32().toRadixString(16).substring(2);
    expect(read('values/colors.xml').toLowerCase(),
        contains('name="ungu_teman">#$hex<'));
    for (final path in [
      'drawable/launch_background.xml',
      'drawable-v21/launch_background.xml',
      'mipmap-anydpi-v26/ic_launcher.xml',
      'values-v31/styles.xml',
      'values-night-v31/styles.xml',
    ]) {
      expect(read(path), contains('@color/ungu_teman'), reason: path);
    }
    for (final size in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
      expect(File('$res/mipmap-$size/ic_launcher_foreground.png').existsSync(),
          isTrue,
          reason: size);
    }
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
      final page = tester.element(find.byType(Scaffold));
      expect(Theme.of(page).scaffoldBackgroundColor,
          TemanColors.light.background);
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
