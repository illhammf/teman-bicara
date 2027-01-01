import 'dart:async';

import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';

import '../features/isyaratku/services/tts_service.dart';
import '../screens/alarm_ring_screen.dart';
import 'jadwal_alarm.dart';
import 'jadwal_service.dart';

/// Membuka layar alarm untuk setiap alarm yang sedang berbunyi, termasuk alarm
/// yang sudah berbunyi sebelum aplikasi dibuka.
StreamSubscription<void> listenForRingingAlarms(
  GlobalKey<NavigatorState> navigatorKey,
) {
  // Dibuat sekarang, bukan saat alarm pertama berbunyi: `FlutterTts` yang
  // terakhir dibuat merebut kabar suara dari papan bicara yang sedang terbuka.
  TextToSpeechService();
  var known = <int>{};

  return Alarm.ringing.listen((ringing) {
    final started = [
      for (final alarm in ringing.alarms)
        if (!known.contains(alarm.id)) alarm,
    ];
    known = {for (final alarm in ringing.alarms) alarm.id};
    if (started.isEmpty) return;

    for (final alarm in started) {
      _openRingScreen(alarm, navigatorKey);
    }
    // Menyiapkan bunyi berikutnya untuk jadwal berulang.
    JadwalAlarm.sync();
  });
}

Future<void> _openRingScreen(
  AlarmSettings alarm,
  GlobalKey<NavigatorState> navigatorKey,
) async {
  final schedules = await JadwalService().loadSchedules();
  final schedule =
      schedules.where((s) => s['id'] == alarm.payload).firstOrNull ??
          // Alarm dari versi lama. Layarnya tetap harus muncul supaya alarm
          // bisa dimatikan.
          {
            'title':
                alarm.notificationSettings.title.replaceFirst('JadwalKu: ', ''),
          };

  // Bila aplikasi dibuka oleh alarm, navigator baru ada setelah gambar pertama.
  while (navigatorKey.currentState == null) {
    await WidgetsBinding.instance.endOfFrame;
  }
  if (!Alarm.ringing.value.containsId(alarm.id)) return;
  navigatorKey.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => AlarmRingScreen(schedule: schedule, alarmId: alarm.id),
    ),
  );
}
