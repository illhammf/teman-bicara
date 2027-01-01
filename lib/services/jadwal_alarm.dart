import 'dart:convert';
import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_colors.dart';
import 'jadwal_service.dart';

const String defaultAlarmSound =
    'assets/audio/freesound_community-hey-there-63200.mp3';

/// Berapa bunyi yang disiapkan di depan untuk jadwal berulang.
///
/// Plugin `alarm` tidak mengenal pengulangan: satu alarm bunyi satu kali.
/// Karena itu beberapa bunyi dipasang sekaligus, lalu ditambah lagi setiap
/// aplikasi dibuka atau alarm berbunyi.
const Map<String, int> _ringsAhead = {'Harian': 14, 'Mingguan': 4};

/// Batas seluruh jadwal. Android menolak lebih dari 500 alarm per aplikasi, dan
/// plugin memasang ulang semuanya setiap aplikasi dibuka.
const int _maxRings = 60;

/// Alarm yang seharusnya terpasang di HP untuk [schedules], dari [now].
List<AlarmSettings> planRings(
  List<Map<String, dynamic>> schedules,
  DateTime now,
) {
  final upcoming = [
    for (final schedule in schedules)
      (
        schedule: schedule,
        times: _upcoming(schedule, now)
            .take(_ringsAhead[schedule['repeatOption']] ?? 1)
            .toList(),
      ),
  ];

  // Bunyi pertama tiap jadwal didahulukan, lalu bunyi kedua, dan seterusnya,
  // supaya jadwal yang banyak tidak membuat jadwal lain tanpa alarm.
  final picked = [
    for (var turn = 0; turn < _maxRings; turn++)
      for (final (:schedule, :times) in upcoming)
        if (turn < times.length) (schedule: schedule, at: times[turn]),
  ].take(_maxRings).toList();

  final lastOf = <Object?, DateTime>{
    for (final ring in picked)
      if (_ringsAhead.containsKey(ring.schedule['repeatOption']))
        ring.schedule['id']: ring.at,
  };
  return [
    for (final (:schedule, :at) in picked)
      _settingsFor(schedule, at, isLast: lastOf[schedule['id']] == at),
  ];
}

/// Waktu bunyi setelah [now], dari yang terdekat. Tak terbatas bila berulang.
Iterable<DateTime> _upcoming(
  Map<String, dynamic> schedule,
  DateTime now,
) sync* {
  final step = switch (schedule['repeatOption']) {
    'Harian' => 1,
    'Mingguan' => 7,
    _ => 0,
  };
  var at = schedule['dateTime'] as DateTime;
  do {
    if (at.isAfter(now) && !isHiddenOn(schedule, at)) yield at;
    at = DateTime(
        at.year, at.month, at.day + step, at.hour, at.minute, at.second);
  } while (step > 0);
}

AlarmSettings _settingsFor(
  Map<String, dynamic> schedule,
  DateTime at, {
  required bool isLast,
}) =>
    AlarmSettings(
      id: _alarmId(schedule['id'] as String, at),
      dateTime: at,
      payload: schedule['id'] as String,
      assetAudioPath: _soundOf(schedule['customPath'] as String?),
      volumeSettings: const VolumeSettings.fixed(),
      // Tanpa ini, jadwal kedua di jam yang sama menghapus alarm yang pertama.
      // Keduanya dibunyikan bergantian.
      allowSameSecondScheduling: true,
      // Di Android alarm tetap berbunyi walau aplikasi ditutup, jadi
      // peringatan bawaan plugin (berbahasa Inggris) hanya membingungkan.
      warningNotificationOnKill: false,
      notificationSettings: NotificationSettings(
        title: 'JadwalKu: ${schedule['title']}',
        body: isLast
            ? 'Buka Teman Bicara sekarang, supaya alarm ini tetap berbunyi '
                'di hari berikutnya.'
            : 'Waktunya untuk melakukan kegiatanmu!',
        stopButton: 'Oke',
        icon: 'ic_notifikasi',
        iconColor: AppColors.primary,
      ),
    );

/// Selalu sama untuk jadwal dan waktu yang sama (FNV-1a, 31 bit). `hashCode`
/// tidak dipakai karena nilainya boleh berubah di versi Dart lain.
int _alarmId(String scheduleId, DateTime at) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode('$scheduleId@${at.toIso8601String()}')) {
    hash = ((hash ^ byte) * 0x01000193) & 0xffffffff;
  }
  return hash % 0x7ffffffe + 1;
}

/// Berkas yang sudah tidak ada akan membuat alarm bisu, jadi diganti nada
/// bawaan.
String _soundOf(String? path) {
  if (path == null || path.isEmpty) return defaultAlarmSound;
  if (path.startsWith('audio/')) return 'assets/$path';
  return File(path).existsSync() ? path : defaultAlarmSound;
}

/// Menyamakan alarm di HP dengan jadwal yang tersimpan.
class JadwalAlarm {
  static Future<bool>? _running;

  /// Dipanggil setelah jadwal berubah, saat alarm berbunyi, dan saat aplikasi
  /// dibuka. False bila ada alarm yang gagal dipasang.
  ///
  /// Selalu bergiliran, supaya dua perubahan beruntun tidak saling menimpa.
  static Future<bool> sync() {
    final previous = _running;
    late final Future<bool> current;
    current = () async {
      await previous;
      return _sync();
    }()
        .whenComplete(() {
      if (identical(_running, current)) _running = null;
    });
    return _running = current;
  }

  static Future<bool> _sync() async {
    try {
      final schedules = await JadwalService().loadSchedules();
      final now = DateTime.now();
      final missing = {
        for (final alarm in planRings(schedules, now)) alarm.id: alarm,
      };

      for (final alarm in await Alarm.getAlarms()) {
        if (missing[alarm.id] == alarm) {
          missing.remove(alarm.id);
        } else if (alarm.dateTime.isAfter(now)
            ? !missing.containsKey(alarm.id)
            : _isCancelled(alarm, schedules)) {
          await Alarm.stop(alarm.id);
        }
      }

      var allSet = true;
      for (final alarm in missing.values) {
        // Satu alarm yang ditolak HP tidak membatalkan yang lain.
        allSet = await _set(alarm) && allSet;
      }
      return allSet;
    } catch (e) {
      debugPrint('Alarm JadwalKu gagal disamakan (${e.runtimeType}).');
      return false;
    }
  }

  static Future<bool> _set(AlarmSettings alarm) async {
    try {
      return await Alarm.set(alarmSettings: alarm);
    } catch (e) {
      debugPrint('Alarm JadwalKu gagal dipasang (${e.runtimeType}).');
      return false;
    }
  }

  /// Alarm yang sudah waktunya mungkin sedang berbunyi. Hanya dihentikan bila
  /// jadwalnya memang sudah dihapus atau ditandai selesai.
  static bool _isCancelled(
    AlarmSettings alarm,
    List<Map<String, dynamic>> schedules,
  ) =>
      alarm.payload != null &&
      !schedules.any(
          (s) => s['id'] == alarm.payload && !isHiddenOn(s, alarm.dateTime));
}
