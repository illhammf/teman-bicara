import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/features/isyaratku/services/tts_service.dart';
import 'package:inkusense/screens/ekspresiku_screen.dart';
import 'package:inkusense/services/alarm_ring_listener.dart';
import 'package:inkusense/services/board_speaker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_alarm.dart';
import '../support/fake_tts.dart';

/// Suara IsyaratKu, EkspresiKu, dan alarm JadwalKu (L-14).
void main() {
  // Yang pertama di daftar belum terpasang, jadi memilihnya berarti bisu.
  final voices = [
    FakeTts.voice('id-id-x-idc-network', 'id-ID',
        network: true, features: 'notInstalled'),
    FakeTts.voice('id-id-x-ide-local', 'id-ID'),
    FakeTts.voice('id-id-x-idd-local', 'id-ID'),
  ];

  void expectCheerfulWoman(FakeTts tts) {
    expect((tts.argumentOf('setVoice')! as Map)['name'], 'id-id-x-idd-local');
    expect(tts.argumentOf('setPitch'), 1.3);
    expect(tts.argumentOf('setSpeechRate'), 0.53);
  }

  testWidgets('IsyaratKu dan alarm: suara terpasang yang sama dengan SimbolKu',
      (tester) async {
    final tts = FakeTts(tester)..voices = voices;
    await TextToSpeechService().speak('halo');
    expect(tts.spoken, ['halo']);
    expectCheerfulWoman(tts);

    await TextToSpeechService().speak('   ');
    expect(tts.spoken, ['halo']);
  });

  testWidgets('tanpa mesin suara: tidak melempar error', (tester) async {
    FakeTts(tester).mode = TtsMode.throws;
    await TextToSpeechService().speak('halo');
    await TextToSpeechService().stop();
  });

  testWidgets('EkspresiKu: suara terpasang yang sama dengan SimbolKu',
      (tester) async {
    tester.view.physicalSize = const Size(824, 1830);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final tts = FakeTts(tester)..voices = voices;
    await tester.pumpWidget(
      MaterialApp(theme: temanTheme(), home: const EkspresikuScreen()),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.enterText(find.byType(TextField), 'aku senang');
    await tester.pump();
    await tester.tap(find.byType(ElevatedButton));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tts.spoken, ['aku senang']);
    expectCheerfulWoman(tts);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('alarm di atas SimbolKu tidak memutus kabar suara papan',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final tts = FakeTts(tester);
    final phone = await FakeAlarm.start();
    final listener = listenForRingingAlarms(GlobalKey());
    final board = BoardSpeaker();
    await TextToSpeechService().speak('Waktunya untuk mandi!');

    SpeakOutcome? outcome;
    board.speak('mau minum').then((value) => outcome = value);
    await tester.pump();
    expect(tts.spoken.last, 'mau minum');
    expect(outcome, SpeakOutcome.started);
    listener.cancel();
    phone.dispose();
  });
}
