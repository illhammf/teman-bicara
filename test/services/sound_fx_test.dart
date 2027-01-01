import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/services/app_settings.dart';
import 'package:inkusense/services/sound_fx.dart';
import 'package:inkusense/widgets/bouncy.dart';
import 'package:inkusense/widgets/teman_maskot.dart';

/// Efek suara hanya berbunyi sebagai jawaban atas sentuhan.
void main() {
  final played = <Sfx>[];

  setUp(() {
    played.clear();
    SoundFx.recorder = played.add;
  });
  tearDown(() {
    SoundFx.recorder = null;
    AppSettings.instance.setSoundEffects(true);
  });

  Future<void> show(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(
        theme: temanTheme(),
        home: Scaffold(body: Center(child: child)),
      ));

  testWidgets('setiap bunyi ada di aplikasi, pendek, dan tidak memekakkan', (
    tester,
  ) async {
    for (final sound in Sfx.values) {
      final path = 'assets/audio/efek/${sound.name}.wav';
      expect(await rootBundle.load(path), isNotNull, reason: path);

      // WAV mono 16-bit 22.050 Hz, dengan kepala berkas 44 byte.
      final bytes = File(path).readAsBytesSync();
      final samples = ByteData.sublistView(bytes, 44);
      final peak = [
        for (var i = 0; i < samples.lengthInBytes; i += 2)
          samples.getInt16(i, Endian.little).abs(),
      ].reduce((a, b) => a > b ? a : b);
      expect(samples.lengthInBytes / 2 / 22050, lessThan(1.5), reason: path);
      expect(peak / 32767, inInclusiveRange(0.2, 0.5), reason: path);
    }
  });

  testWidgets('tombol lompat berbunyi sekali per ketukan', (tester) async {
    await show(tester, Bouncy(onTap: () {}, child: const Text('A')));
    expect(played, isEmpty);
    await tester.tap(find.text('A'));
    expect(played, [Sfx.ketuk]);
  });

  testWidgets('tombol utama berbunyi sekali per ketukan', (tester) async {
    await show(
      tester,
      SingleChildScrollView(
        child: Column(children: [
          const SizedBox(height: 200),
          ElevatedButton(onPressed: () {}, child: const Text('A')),
          const ElevatedButton(onPressed: null, child: Text('mati')),
          const SizedBox(height: 2000),
        ]),
      ),
    );
    await tester.tap(find.text('mati'));
    // Menggulir layar dari atas tombol bukan ketukan.
    await tester.drag(find.text('A'), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(played, isEmpty);
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(played, [Sfx.ketuk]);
  });

  testWidgets('maskot mengobrol saat disentuh, tidak saat muncul', (
    tester,
  ) async {
    await show(tester, TemanMaskot(size: 100, onTap: () {}));
    await tester.pumpAndSettle();
    expect(played, isEmpty);
    await tester.tap(find.byType(TemanMaskot));
    await tester.pumpAndSettle();
    expect(played, [Sfx.obrol]);
  });

  testWidgets('senyap: dimatikan, tombol mati, atau punya suara sendiri', (
    tester,
  ) async {
    await show(
      tester,
      Column(children: [
        const Bouncy(onTap: null, child: Text('mati')),
        Bouncy(sound: null, onTap: () {}, child: const Text('bersuara')),
        Bouncy(onTap: () {}, child: const Text('biasa')),
      ]),
    );
    await tester.tap(find.text('mati'));
    await tester.tap(find.text('bersuara'));
    AppSettings.instance.setSoundEffects(false);
    await tester.tap(find.text('biasa'));
    expect(played, isEmpty);
  });
}
