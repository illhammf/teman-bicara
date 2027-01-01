import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../services/board_speaker.dart';

/// Suara IsyaratKu dan alarm JadwalKu, sama dengan suara SimbolKu.
class TextToSpeechService {
  // Menggunakan Singleton pattern agar instance TTS sama di seluruh aplikasi
  static final TextToSpeechService _instance = TextToSpeechService._internal();
  factory TextToSpeechService() => _instance;
  TextToSpeechService._internal();

  final FlutterTts _flutterTts = FlutterTts();

  /// Membacakan teks. Ucapan sebelumnya dihentikan dulu.
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    try {
      await _flutterTts.stop();
      await useCheerfulVoice(_flutterTts);
      await _flutterTts.speak(text);
    } catch (e) {
      debugPrint('Teks tidak bisa dibacakan (${e.runtimeType}).');
    }
  }

  /// Menghentikan pembacaan teks
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (_) {
      // Tidak ada yang sedang berbicara.
    }
  }
}
