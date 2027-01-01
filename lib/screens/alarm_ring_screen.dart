import 'dart:math';

import 'package:flutter/material.dart';
import 'package:alarm/alarm.dart';
import '../features/isyaratku/services/tts_service.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../constants/feature_style.dart';
import '../widgets/pop_in.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_maskot.dart';

class AlarmRingScreen extends StatefulWidget {
  final Map<String, dynamic> schedule;

  const AlarmRingScreen({super.key, required this.schedule});

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen> {
  @override
  void initState() {
    super.initState();
    // Tambahkan Suara Robot Pintar (TTS) untuk membacakan jadwal jika bukan custom record
    // Jika custom record, maka alarm package sudah otomatis memainkan audionya sebagai ringtone.
    final bool isCustomVoice =
        widget.schedule['ringtoneType'] == 'custom_voice';
    if (!isCustomVoice) {
      Future.delayed(const Duration(seconds: 1), () {
        TextToSpeechService()
            .speak("Waktunya untuk ${widget.schedule['title']}!");
      });
    }
  }

  void _stopAlarm() {
    final sid = widget.schedule['id'] as String;
    final intId =
        int.tryParse(sid.substring(sid.length > 8 ? sid.length - 8 : 0));
    if (intId != null) {
      Alarm.stop(intId);
    }
    TextToSpeechService().stop(); // Hentikan suara robot
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: AnnotatedRegion(
        value: purpleSystemBars,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 8),
                    child: Column(
                      children: [
                        const _RingingPicture(),
                        const SizedBox(height: 20),
                        PopIn(
                          order: 3,
                          child: SpeechBubble(
                            color: context.colors.surface,
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
                            child: Column(
                              children: [
                                Text(
                                  'Hore! Waktunya',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: context.colors.textSecondary,
                                  ),
                                ),
                                Text(
                                  schedule['title'],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 36,
                                    height: 1.2,
                                    fontWeight: FontWeight.w800,
                                    color: context.colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const TemanMaskot(size: 150, talking: true),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.music_note,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                schedule['ringtoneType'] == 'custom_voice'
                                    ? 'Instruksi suara'
                                    : "Nada: ${schedule['ringtone'] ?? 'Default'}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Selalu terlihat, sekecil apa pun layarnya.
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
                child: ElevatedButton(
                  onPressed: _stopAlarm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size(240, 68),
                  ),
                  child: const Text('Oke, siap!', style: TextStyle(fontSize: 24)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gambar JadwalKu yang bergoyang selama alarm berbunyi.
class _RingingPicture extends StatefulWidget {
  const _RingingPicture();

  @override
  State<_RingingPicture> createState() => _RingingPictureState();
}

class _RingingPictureState extends State<_RingingPicture>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.reset();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Bergoyang cepat, lalu diam sebentar.
        final shake = (_controller.value / 0.6).clamp(0.0, 1.0);
        return Transform.rotate(
          angle: sin(shake * 6 * pi) * 0.16 * (1 - shake),
          child: child,
        );
      },
      child: PictureTile(
        color: FeatureStyle.jadwalKu.color,
        asset: FeatureStyle.jadwalKu.picture,
        size: 150,
      ),
    );
  }
}
