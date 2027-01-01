import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/screens/captionku_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_speech.dart';

void main() {
  late FakeSpeech engine;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    engine = FakeSpeech.install();
  });

  Future<void> wait(WidgetTester tester, int milliseconds) async {
    for (var i = 0; i < milliseconds; i += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: temanTheme(),
        home: CaptionkuScreen(now: tester.binding.clock.now),
      ),
    );
    await wait(tester, 300);
    await tester.tap(find.text('Mulai'));
    await wait(tester, 300);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  testWidgets('setelah satu kalimat selesai, kalimat berikutnya tetap didengar',
      (tester) async {
    await start(tester);
    engine.say('halo');
    engine.say('halo apa kabar');
    engine.finish('halo apa kabar');
    await wait(tester, 1000);
    expect(engine.hearing, isTrue,
        reason: 'layarnya menulis "Mendengarkan…", jadi memang harus begitu');

    engine.say('saya mau makan');
    await wait(tester, 200);
    expect(find.text('halo apa kabar saya mau makan'), findsOneWidget);
    await close(tester);
  });

  testWidgets('layar dibuka untuk kedua kalinya: tetap terus mendengarkan',
      (tester) async {
    await start(tester);
    await close(tester);
    await start(tester);
    engine.fail('error_speech_timeout');
    await wait(tester, 1000);
    expect(engine.hearing, isTrue);
    await close(tester);
  });

  testWidgets('jeda lama: kalimat berikutnya dipisah satu baris kosong',
      (tester) async {
    await start(tester);
    engine.finish('halo apa kabar');
    await wait(tester, 5000);
    engine.say('saya mau makan');
    await wait(tester, 200);
    expect(find.text('halo apa kabar\n\nsaya mau makan'), findsOneWidget);
    await close(tester);
  });

  testWidgets('mesin mengganti teks di tengah sesi: kalimat lama tidak hilang',
      (tester) async {
    await start(tester);
    engine.say('halo apa kabar', segmentDone: true);
    await wait(tester, 500);
    engine.say('saya');
    engine.say('saya mau makan');
    await wait(tester, 200);
    expect(find.text('halo apa kabar saya mau makan'), findsOneWidget);
    await close(tester);
  });

  testWidgets('hening: terus mendengarkan tanpa pesan error', (tester) async {
    await start(tester);
    for (var i = 0; i < 5; i++) {
      engine.fail(i.isEven ? 'error_speech_timeout' : 'error_no_match');
      await wait(tester, 1000);
      expect(engine.hearing, isTrue);
    }
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Berhenti'), findsOneWidget);
    await close(tester);
  });

  testWidgets('gangguan sebentar: lanjut sendiri, teksnya tetap ada',
      (tester) async {
    await start(tester);
    engine.say('halo apa kabar');
    engine.fail('error_busy');
    await wait(tester, 1000);
    expect(engine.hearing, isTrue);
    expect(find.text('halo apa kabar'), findsOneWidget);
    await close(tester);
  });

  testWidgets('gangguan terus-menerus: berhenti dan diberi tahu',
      (tester) async {
    await start(tester);
    engine.finish('halo apa kabar');
    await wait(tester, 1000);
    for (var i = 0; i < 4; i++) {
      engine.fail('error_network');
      await wait(tester, 1000);
    }
    expect(find.textContaining('Suara belum bisa ditangkap'), findsOneWidget);
    expect(find.text('halo apa kabar'), findsOneWidget);
    expect(find.text('Simpan ke Riwayat'), findsOneWidget);
    await close(tester);
  });

  testWidgets('Berhenti: kata terakhir yang datang terlambat tetap masuk',
      (tester) async {
    await start(tester);
    engine.say('saya mau');
    await wait(tester, 200);
    await tester.tap(find.text('Berhenti'));
    await wait(tester, 300);
    engine.finishLate('saya mau makan');
    await wait(tester, 200);
    expect(find.text('saya mau makan'), findsOneWidget);
    expect(engine.hearing, isFalse);

    // Setelah Ulangi, kabar lama tidak muncul lagi.
    await tester.tap(find.text('Ulangi'));
    await wait(tester, 300);
    engine.finishLate('saya mau makan');
    await wait(tester, 200);
    expect(find.text('Mulai'), findsOneWidget);
    await close(tester);
  });
}
