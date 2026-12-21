import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/services/board_speaker.dart';

import '../support/fake_tts.dart';

void main() {
  late FakeTts tts;
  late BoardSpeaker speaker;

  /// `testWidgets` memakai jam palsu, jadi batas waktu 5 detik tidak ditunggu
  /// sungguhan.
  void speakerTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        tts = FakeTts(tester);
        speaker = BoardSpeaker();
        await body(tester);
      });

  /// Hasil `speak`, atau null bila belum ada kabar setelah [wait].
  Future<SpeakOutcome?> speak(
    WidgetTester tester,
    String text, {
    Duration wait = Duration.zero,
  }) async {
    SpeakOutcome? outcome;
    speaker.speak(text).then((value) => outcome = value);
    await tester.pump(wait);
    return outcome;
  }

  speakerTest('berhasil saat mesin suara benar-benar mulai', (tester) async {
    expect(await speak(tester, 'saya mau makan'), SpeakOutcome.started);
    expect(tts.spoken, ['saya mau makan']);
    expect(tts.argumentOf('setVoice'),
        {'name': 'id-id-lokal', 'locale': 'id-ID'});
    expect(tts.argumentOf('setSpeechRate'), 0.5);
    expect(tts.argumentOf('setPitch'), 1.0);
  });

  speakerTest('perintah diterima tapi belum mulai = belum berhasil', (
    tester,
  ) async {
    tts.mode = TtsMode.silent;
    expect(await speak(tester, 'makan'), isNull);
    await tts.send('speak.onStart', true);
    speaker.stop();
    await tester.pump();
  });

  speakerTest('error dari mesin suara', (tester) async {
    tts.mode = TtsMode.error;
    expect(await speak(tester, 'makan'), SpeakOutcome.failed);
    // Bisa dicoba lagi.
    tts.mode = TtsMode.speaks;
    expect(await speak(tester, 'makan'), SpeakOutcome.started);
  });

  speakerTest('plugin melempar error', (tester) async {
    tts.mode = TtsMode.throws;
    expect(await speak(tester, 'makan'), SpeakOutcome.failed);
  });

  speakerTest('tidak ada kabar: noResponse setelah 5 detik, lalu dihentikan', (
    tester,
  ) async {
    tts.mode = TtsMode.silent;
    SpeakOutcome? outcome;
    speaker.speak('makan').then((value) => outcome = value);
    await tester.pump(const Duration(milliseconds: 4900));
    expect(outcome, isNull);
    tts.calls.clear();
    await tester.pump(const Duration(milliseconds: 200));
    expect(outcome, SpeakOutcome.noResponse);
    // Supaya suara yang tertahan tidak keluar belakangan.
    expect(tts.methods, ['stop']);
  });

  speakerTest('tanpa mesin suara: langsung diberi tahu, speak tidak dikirim', (
    tester,
  ) async {
    tts.engines = [];
    expect(await speak(tester, 'makan'), SpeakOutcome.noResponse);
    expect(await speak(tester, 'makan'), SpeakOutcome.noResponse);
    expect(tts.spoken, isEmpty);

    // Dipasang selagi halaman terbuka.
    tts.engines = ['com.google.android.tts'];
    expect(await speak(tester, 'makan'), SpeakOutcome.started);
  });

  speakerTest('platform tanpa getEngines tetap berbicara', (tester) async {
    tts.engines = null;
    expect(await speak(tester, 'makan'), SpeakOutcome.started);
  });

  speakerTest('ucapan baru menggantikan yang lama', (tester) async {
    tts.mode = TtsMode.silent;
    SpeakOutcome? first;
    speaker.speak('makan').then((value) => first = value);
    await tester.pump();
    tts.mode = TtsMode.speaks;
    expect(await speak(tester, 'minum'), SpeakOutcome.started);
    expect(first, SpeakOutcome.superseded);
  });

  speakerTest('dua ketukan cepat: hanya yang terakhir diucapkan', (
    tester,
  ) async {
    SpeakOutcome? first;
    speaker.speak('makan').then((value) => first = value);
    expect(await speak(tester, 'minum'), SpeakOutcome.started);
    expect(first, SpeakOutcome.superseded);
    expect(tts.spoken, ['minum']);
  });

  speakerTest('stop membatalkan ucapan yang sedang disiapkan', (tester) async {
    SpeakOutcome? outcome;
    speaker.speak('makan').then((value) => outcome = value);
    speaker.stop();
    await tester.pump();
    expect(outcome, SpeakOutcome.superseded);
    expect(tts.spoken, isEmpty);
  });

  speakerTest('tanpa Bahasa Indonesia tetap berbicara, tapi diberi tahu', (
    tester,
  ) async {
    tts
      ..voices = [FakeTts.voice('en-us', 'en-US')]
      ..languageAvailable = false;
    expect(
      await speak(tester, 'makan'),
      SpeakOutcome.startedWithoutIndonesian,
    );

    // Suara dipasang selagi halaman terbuka.
    tts.voices = [FakeTts.voice('id-baru', 'id-ID')];
    expect(await speak(tester, 'makan'), SpeakOutcome.started);
  });

  speakerTest('daftar suara kosong: bahasa Indonesia dipilih lewat setLanguage',
      (tester) async {
    tts.voices = [];
    expect(await speak(tester, 'makan'), SpeakOutcome.started);
    expect(tts.argumentOf('setLanguage'), 'id-ID');
  });

  group('pickIndonesianVoice', () {
    test('suara yang tidak butuh internet didahulukan', () {
      expect(
        pickIndonesianVoice([
          FakeTts.voice('en', 'en-US'),
          FakeTts.voice('id-online', 'id-ID', network: true),
          FakeTts.voice('id-lokal', 'id-ID'),
        ]),
        {'name': 'id-lokal', 'locale': 'id-ID'},
      );
    });

    test('suara online dipakai bila tidak ada yang lokal', () {
      expect(
        pickIndonesianVoice([
          FakeTts.voice('id-online', 'id-ID', network: true),
        ]),
        {'name': 'id-online', 'locale': 'id-ID'},
      );
    });

    test('suara yang belum terpasang dilewati', () {
      expect(
        pickIndonesianVoice([
          FakeTts.voice('id-a', 'id-ID', features: 'x\tnotInstalled'),
        ]),
        isNull,
      );
    });

    test('hanya bahasa Indonesia', () {
      for (final locale in ['id', 'id-ID', 'id_ID', 'in-ID', 'ind-IDN']) {
        expect(pickIndonesianVoice([FakeTts.voice('a', locale)]), isNotNull,
            reason: locale);
      }
      for (final locale in ['en-ID', 'jv-ID', 'it-IT', '']) {
        expect(pickIndonesianVoice([FakeTts.voice('a', locale)]), isNull,
            reason: locale);
      }
    });

    test('data suara yang tidak dikenal tidak membuat error', () {
      expect(pickIndonesianVoice([null, 'x', <String, String>{}]), isNull);
    });
  });

  test('Android 11+: aplikasi boleh melihat layanan suara', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync()
        .replaceAll('\r\n', '\n');
    final queries = manifest.substring(
      manifest.indexOf('<queries>'),
      manifest.indexOf('</queries>'),
    );
    expect(queries, contains('android.intent.action.TTS_SERVICE'));
  });
}
