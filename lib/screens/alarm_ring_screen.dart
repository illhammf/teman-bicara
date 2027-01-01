import 'dart:async';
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
  final int alarmId;

  const AlarmRingScreen({
    super.key,
    required this.schedule,
    required this.alarmId,
  });

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen> {
  Timer? _speakTimer;
  late final StreamSubscription<void> _ringing;
  bool _isClosed = false;

  @override
  void initState() {
    super.initState();
    // Bacakan nama jadwal, kecuali nadanya rekaman suara sendiri.
    if (widget.schedule['ringtoneType'] != 'custom_voice') {
      _speakTimer = Timer(const Duration(seconds: 1), () {
        TextToSpeechService()
            .speak("Waktunya untuk ${widget.schedule['title']}!");
      });
    }
    // Alarm juga bisa dimatikan dari notifikasi. Kabar pertama dilewati karena
    // isinya keadaan saat layar ini dibuka.
    _ringing = Alarm.ringing.skip(1).listen((ringing) {
      if (!ringing.containsId(widget.alarmId)) _close();
    });
  }

  @override
  void dispose() {
    _ringing.cancel();
    _silence();
    super.dispose();
  }

  void _stopAlarm() {
    Alarm.stop(widget.alarmId);
    _close();
  }

  void _silence() {
    if (_speakTimer == null) return;
    _speakTimer!.cancel();
    TextToSpeechService().stop();
  }

  void _close() {
    if (_isClosed || !mounted) return;
    _isClosed = true;
    _silence();
    final route = ModalRoute.of(context)!;
    if (route.isCurrent) {
      Navigator.pop(context);
    } else {
      // Tertutup layar lain, misalnya alarm kedua di jam yang sama.
      Navigator.of(context).removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = widget.schedule;
    // Tombol kembali tidak mematikan alarm, jadi layarnya tidak ikut ditutup.
    return PopScope(
      canPop: false,
      child: Scaffold(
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
                              padding:
                                  const EdgeInsets.fromLTRB(24, 16, 24, 18),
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
                    child: const Text('Oke, siap!',
                        style: TextStyle(fontSize: 24)),
                  ),
                ),
              ],
            ),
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
