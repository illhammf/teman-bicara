import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'app_settings.dart';

/// Efek suara. Berkasnya dibuat oleh `tool/suara/buat_suara.py`.
enum Sfx {
  /// Kartu, menu, atau pilihan ditekan.
  ketuk,

  /// Maskot disentuh.
  obrol,

  /// Jawaban kuis benar.
  benar,

  /// Jawaban kuis belum tepat.
  salah,

  /// Kuis selesai.
  hore,
}

/// Bunyi kecil sebagai jawaban atas sentuhan anak. Tidak pernah berbunyi
/// sendiri, supaya tidak mengagetkan.
abstract final class SoundFx {
  static final _players = <Sfx, AudioPlayer>{};

  /// Diganti tes untuk mencatat bunyi tanpa memutarnya.
  @visibleForTesting
  static void Function(Sfx sound)? recorder;

  /// Dipanggil sekali saat aplikasi dibuka. Tanpa ini semua bunyi senyap.
  static Future<void> init() async {
    for (final sound in Sfx.values) {
      try {
        final player = AudioPlayer();
        await player.setAudioContext(AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            // Tidak menghentikan suara lain, misalnya kalimat yang dibacakan.
            audioFocus: AndroidAudioFocus.none,
          ),
        ));
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('audio/efek/${sound.name}.wav'));
        _players[sound] = player;
      } catch (e) {
        // Hanya hiasan: aplikasi tetap jalan tanpa bunyi ini.
        debugPrint('Efek suara ${sound.name} tidak dimuat (${e.runtimeType}).');
      }
    }
  }

  static void play(Sfx sound) {
    if (!AppSettings.instance.soundEffects) return;
    recorder?.call(sound);
    final player = _players[sound];
    if (player != null) _restart(player);
  }

  static Future<void> _restart(AudioPlayer player) async {
    try {
      await player.stop();
      await player.resume();
    } catch (e) {
      debugPrint('Efek suara gagal diputar (${e.runtimeType}).');
    }
  }
}
