import 'dart:async';
import 'dart:convert';

// Hanya dipakai untuk menggantikan sisi Android.
// ignore: depend_on_referenced_packages
import 'package:speech_to_text_platform_interface/speech_to_text_platform_interface.dart';

/// Pengenal suara Android palsu. Urutan kabarnya mengikuti
/// `SpeechToTextPlugin.kt` versi 7.5.0; kode Dart plugin-nya asli.
class FakeSpeech extends SpeechToTextPlatform {
  /// Plugin merasa sedang mendengarkan.
  bool _listening = false;

  /// Mesin suara benar-benar menangkap suara. Setelah satu ucapan selesai,
  /// nilainya false walaupun plugin masih merasa mendengarkan.
  bool hearing = false;

  bool _resultSent = false;
  Duration _pauseFor = const Duration(seconds: 1);
  Timer? _endTimer;
  int sessions = 0;

  static FakeSpeech install() {
    final fake = FakeSpeech();
    SpeechToTextPlatform.instance = fake;
    // SpeechToText adalah singleton: tanpa ini, kabar masih menuju mesin dari
    // tes sebelumnya.
    fake
      ..onTextRecognition = _last?.onTextRecognition
      ..onError = _last?.onError
      ..onStatus = _last?.onStatus
      ..onSoundLevel = _last?.onSoundLevel;
    return _last = fake;
  }

  static FakeSpeech? _last;

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<bool> initialize({
    dynamic debugLogging = false,
    List<SpeechConfigOption>? options,
  }) async =>
      true;

  @override
  Future<bool> listen({
    String? localeId,
    dynamic partialResults = true,
    dynamic onDevice = false,
    int listenMode = 0,
    dynamic sampleRate = 0,
    SpeechListenOptions? options,
  }) async {
    if (_listening) return false;
    _pauseFor = options?.pauseFor ?? const Duration(seconds: 1);
    _resultSent = false;
    hearing = true;
    sessions++;
    _notify(listening: true);
    return true;
  }

  @override
  Future<void> stop() async {
    hearing = false;
    if (_listening) _notify(listening: false);
  }

  @override
  Future<void> cancel() => stop();

  /// Orang berbicara. Hilang begitu saja bila mesinnya tidak mendengarkan.
  void say(String words, {bool segmentDone = false}) {
    if (hearing) _send(words, segmentDone ? 1 : 0);
  }

  /// Ucapan selesai: hasil akhirnya dikirim, lalu mesin berhenti mendengarkan.
  /// Plugin baru mengabarkan "selesai" setelah `pauseFor`.
  void finish(String words) {
    if (!hearing) return;
    hearing = false;
    _endTimer = Timer(_pauseFor, () {
      if (_listening) _notify(listening: false);
    });
    _send(words, 2);
  }

  /// Hasil akhir yang datang setelah tombol Berhenti ditekan.
  void finishLate(String words) => _send(words, 2);

  void fail(String error) {
    hearing = false;
    if (_listening) _notify(listening: false);
    onError?.call(jsonEncode({'errorMsg': error, 'permanent': true}));
  }

  void _send(String words, int type) {
    _resultSent = true;
    onTextRecognition?.call(jsonEncode({
      'alternates': [
        {'recognizedWords': words, 'confidence': 0.9},
      ],
      'resultType': type,
    }));
  }

  void _notify({required bool listening}) {
    _listening = listening;
    onStatus?.call(listening ? 'listening' : 'notListening');
    if (listening) return;
    _endTimer?.cancel();
    onStatus?.call(_resultSent ? 'done' : 'doneNoResult');
  }
}
