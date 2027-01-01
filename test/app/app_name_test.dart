import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_constants.dart';
import 'package:inkusense/main.dart';
import 'package:inkusense/screens/auth/login_screen.dart';
import 'package:inkusense/screens/auth/register_screen.dart';
import 'package:inkusense/screens/tentang_inkusense_screen.dart';
import 'package:inkusense/services/backend_status.dart';
import 'package:inkusense/widgets/app_name_text.dart';
import 'package:inkusense/widgets/teman_maskot.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';

/// Nama tampilan "Teman Bicara" (permintaan Bu Qori, 2026-12-21). ID aplikasi,
/// nama paket Dart, nama file, dan database lokal sengaja tetap memakai nama
/// lama.
void main() {
  final oldName = RegExp('inkl?u ?sense', caseSensitive: false);

  setUp(() {
    BackendStatus.isSupabaseAvailable = false;
    SharedPreferences.setMockInitialValues({});
  });

  test('tidak ada nama lama di teks yang tampil', () {
    // Nama teknis yang boleh tetap: path file, import, dan database lokal.
    final technical = RegExp(r'^(package:|assets/)|\.(dart|db)$');
    final literal = RegExp(r'''\'(?:\\.|[^\'\\])*\'|"(?:\\.|[^"\\])*"''');
    final offenders = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        for (final match in literal.allMatches(lines[i])) {
          final text = match[0]!.substring(1, match[0]!.length - 1);
          if (oldName.hasMatch(text) && !technical.hasMatch(text)) {
            offenders.add('${file.path}:${i + 1}');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('logo bertuliskan nama lama tidak dipakai layar mana pun', () {
    final users = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            file.readAsStringSync().contains("'assets/images/logo_inkusense"))
          file.path,
    ];
    expect(users, isEmpty);
    expect(File('assets/images/logo_inkusense.png').existsSync(), isTrue);
  });

  test('label Android dan iOS berganti, ID aplikasi tetap', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="${AppConstants.appName}"'));

    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    for (final key in ['CFBundleDisplayName', 'CFBundleName']) {
      final value =
          RegExp('<key>$key</key>\\s*<string>(.*?)</string>').firstMatch(plist);
      expect(value?.group(1), AppConstants.appName, reason: key);
    }

    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "com.inkusense.app"'));
    expect(gradle, contains('namespace = "com.inkusense.app"'));
  });

  test('nama aplikasi adalah "Teman Bicara"', () {
    expect(AppConstants.appName, 'Teman Bicara');
  });

  testWidgets('splash dan judul aplikasi memakai nama baru', (tester) async {
    await tester.pumpWidget(const InkuSenseApp());
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      'Teman Bicara',
    );
    expect(find.text('Teman Bicara'), findsOneWidget);
  });

  testWidgets('login, daftar, dan Tentang menampilkan nama sebagai teks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1350, 2800);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await ignoringLayoutNoise(() async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Masuk ke Teman Bicara'), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(TemanMaskot), findsOneWidget);
    });

    await tester.pumpWidget(const MaterialApp(home: TentangInkusenseScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Tentang Teman Bicara'), findsWidgets);
    expect(find.byType(AppNameText), findsOneWidget);
    expect(find.text('© Teman Bicara Project'), findsOneWidget);
  });

  testWidgets('nama tetap utuh di ruang sempit dan huruf sistem 2x', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(
            child: SizedBox(
              width: 90,
              height: 60,
              child: AppNameText(fontSize: 40),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.byType(AppNameText)).width, lessThanOrEqualTo(90));
    expect(find.text('Teman Bicara'), findsOneWidget);
  });
}
