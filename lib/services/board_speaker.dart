import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

enum SpeakOutcome {
  /// Suara mulai keluar, dalam Bahasa Indonesia.
  started,

  /// Suara mulai keluar, tetapi HP tidak punya suara Bahasa Indonesia.
  startedWithoutIndonesian,

  /// Mesin suara melaporkan kegagalan.
  failed,

  /// Tidak ada mesin suara, atau tidak ada kabar sampai batas waktu.
  noResponse,

  /// Digantikan ucapan lain, atau dihentikan sebelum mulai.
  superseded,
}

/// Suara papan bicara. Berhasil berarti mesin suara benar-benar mulai
/// berbicara, bukan sekadar menerima perintah.
///
/// Dibuat per halaman, bukan singleton: `FlutterTts()` yang terakhir dibuat
/// mengambil alih kabar dari plugin.
class BoardSpeaker {
  BoardSpeaker() {
    _tts.setStartHandler(() => _finish(
          _indonesianReady
              ? SpeakOutcome.started
              : SpeakOutcome.startedWithoutIndonesian,
        ));
    _tts.setErrorHandler((_) => _finish(SpeakOutcome.failed));
  }

  static const Duration startTimeout = Duration(seconds: 5);

  final FlutterTts _tts = FlutterTts();
  bool _indonesianReady = false;
  Completer<SpeakOutcome>? _pending;
  Timer? _timer;

  /// Tidak pernah melempar error.
  Future<SpeakOutcome> speak(String text) {
    _finish(SpeakOutcome.superseded);
    final pending = _pending = Completer<SpeakOutcome>();
    _timer = Timer(startTimeout, () {
      _finish(SpeakOutcome.noResponse);
      // Supaya suara yang tertahan tidak keluar belakangan.
      _stopEngine();
    });
    _start(text, pending);
    return pending.future;
  }

  Future<void> stop() {
    _finish(SpeakOutcome.superseded);
    return _stopEngine();
  }

  void _finish(SpeakOutcome outcome) {
    _timer?.cancel();
    _pending?.complete(outcome);
    _pending = null;
  }

  Future<void> _start(String text, Completer<SpeakOutcome> pending) async {
    try {
      await _tts.stop();
      // Tanpa mesin suara, plugin menahan `speak` tanpa pernah menjawab.
      final hasEngine = await _hasEngine();
      if (pending != _pending) return;
      if (!hasEngine) return _finish(SpeakOutcome.noResponse);
      if (!_indonesianReady) _indonesianReady = await useCheerfulVoice(_tts);
      if (pending != _pending) return;
      await _tts.speak(text);
    } catch (_) {
      if (pending == _pending) _finish(SpeakOutcome.failed);
    }
  }

  Future<void> _stopEngine() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Tidak ada yang sedang berbicara.
    }
  }

  Future<bool> _hasEngine() async {
    try {
      final engines = await _tts.getEngines;
      return engines is! List || engines.isNotEmpty;
    } catch (_) {
      // Hanya Android yang punya daftar mesin suara.
      return true;
    }
  }
}

/// Memasang suara Teman Bicara di [tts]: ceria seperti teman bermain, tetapi
/// tetap jelas. True bila HP punya suara Bahasa Indonesia.
///
/// Dipakai semua fitur karena pengaturannya milik mesin suara, bukan milik
/// satu halaman.
Future<bool> useCheerfulVoice(FlutterTts tts) async {
  // Nadanya lebih tinggi dan sedikit lebih cepat. Di Android, 0,5 = kecepatan
  // normal.
  await tts.setSpeechRate(0.53);
  await tts.setPitch(1.3);
  final voices = await tts.getVoices;
  final voice = voices is List ? pickIndonesianVoice(voices) : null;
  return voice != null && await tts.setVoice(voice) == 1 ||
      await tts.setLanguage('id-ID') == 1;
}

/// Suara Bahasa Indonesia yang terpasang. Yang tidak butuh internet
/// didahulukan, lalu suara perempuan. Null bila tidak ada.
Map<String, String>? pickIndonesianVoice(List<dynamic> voices) {
  final indonesian = RegExp(r'^(id|in|ind)([-_]|$)', caseSensitive: false);
  Map<String, String>? best;
  var bestRank = 0;
  for (final voice in voices.whereType<Map<dynamic, dynamic>>()) {
    final name = voice['name'], locale = voice['locale'];
    if (name is! String || locale is! String) continue;
    if (!indonesian.hasMatch(locale)) continue;
    if ('${voice['features']}'.split('\t').contains('notInstalled')) continue;
    final rank = (voice['network_required'] == '1' ? 3 : 0) + _voiceRank(name);
    if (best == null || rank < bestRank) {
      best = {'name': name, 'locale': locale};
      bestRank = rank;
    }
  }
  return best;
}

/// Perempuan 0, tidak diketahui 1, laki-laki 2.
///
/// Android tidak memberi tahu jenis suara, jadi dikenali dari namanya. Suara
/// Google: daftar `id.json` di github.com/readium/speech. Suara Samsung:
/// akhiran `SMTf` dan `SMTm`.
int _voiceRank(String name) {
  final id = name.toLowerCase();
  if (RegExp(r'x-id[cd](-|$)|-language$|smtf|female').hasMatch(id)) return 0;
  if (RegExp(r'x-(ide|dfz)(-|$)|smtm|male').hasMatch(id)) return 2;
  return 1;
}
