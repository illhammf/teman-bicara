import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_colors.dart';
import 'package:inkusense/services/jadwal_alarm.dart';
import 'package:inkusense/services/jadwal_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_alarm.dart';

Map<String, dynamic> jadwal(
  String id,
  DateTime at, {
  String title = 'Sikat gigi',
  String repeat = 'Tidak',
  List<DateTime> hidden = const [],
  String? sound,
}) =>
    {
      'id': id,
      'title': title,
      'dateTime': at,
      'repeatOption': repeat,
      'hiddenDates': [for (final day in hidden) day.toIso8601String()],
      'ringtoneType': 'asset',
      'customPath': sound,
    };

/// Hari ke-[days] dari hari ini, pukul [hour].[minute].
DateTime day(int days, [int hour = 0, int minute = 0]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour, minute);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('planRings', () {
    final now = DateTime(2027, 1, 30, 10, 0);

    List<DateTime> times(List<Map<String, dynamic>> schedules) =>
        [for (final ring in planRings(schedules, now)) ring.dateTime];

    test('sekali: hanya bila belum lewat', () {
      expect(times([jadwal('a', DateTime(2027, 1, 30, 10, 1))]),
          [DateTime(2027, 1, 30, 10, 1)]);
      expect(times([jadwal('a', DateTime(2027, 1, 30, 9, 59))]), isEmpty);
    });

    test('setiap hari: 14 hari ke depan, jam tetap, lewat pergantian bulan',
        () {
      final plan =
          times([jadwal('a', DateTime(2027, 1, 30, 18, 30), repeat: 'Harian')]);
      expect(plan, hasLength(14));
      expect(plan.first, DateTime(2027, 1, 30, 18, 30));
      expect(plan[2], DateTime(2027, 2, 1, 18, 30));
      expect(plan.last, DateTime(2027, 2, 12, 18, 30));
    });

    test('setiap hari: dimulai lama sebelumnya dan jam hari ini sudah lewat',
        () {
      final plan =
          times([jadwal('a', DateTime(2026, 11, 2, 6), repeat: 'Harian')]);
      expect(plan.first, DateTime(2027, 1, 31, 6));
    });

    test('belum berbunyi sebelum tanggal mulainya', () {
      final plan =
          times([jadwal('a', DateTime(2027, 2, 3, 6), repeat: 'Harian')]);
      expect(plan.first, DateTime(2027, 2, 3, 6));
    });

    test('setiap minggu: hari yang sama, empat minggu', () {
      // 2027-01-28 hari Kamis.
      final plan =
          times([jadwal('a', DateTime(2027, 1, 28, 7), repeat: 'Mingguan')]);
      expect(plan, [
        DateTime(2027, 2, 4, 7),
        DateTime(2027, 2, 11, 7),
        DateTime(2027, 2, 18, 7),
        DateTime(2027, 2, 25, 7),
      ]);
    });

    test('tanggal yang ditandai selesai dilewati', () {
      final plan = times([
        jadwal('a', DateTime(2027, 1, 30, 18),
            repeat: 'Harian', hidden: [DateTime(2027, 1, 30)]),
      ]);
      expect(plan.first, DateTime(2027, 1, 31, 18));
    });

    test('jadwal berjam sama tetap punya alarm sendiri-sendiri', () {
      final at = DateTime(2027, 1, 30, 18);
      // Bentuk id jadwal tunggal dan id dari "5 jadwal sekaligus".
      final plan = planRings([
        jadwal('1798000000000', at),
        jadwal('1798000000001_0', at),
        jadwal('1798000000001_1', at),
      ], now);
      expect({for (final ring in plan) ring.id}, hasLength(3));
      expect(plan.every((r) => r.allowSameSecondScheduling), isTrue);
      expect(plan.every((r) => r.id > 0 && r.id <= 0x7fffffff), isTrue);
    });

    test('banyak jadwal: dibatasi 60, tetapi tiap jadwal tetap kebagian', () {
      final plan = planRings([
        for (var i = 0; i < 20; i++)
          jadwal('h$i', DateTime(2027, 1, 30, 11, i), repeat: 'Harian'),
        jadwal('jauh', DateTime(2027, 12, 1, 7)),
      ], now);
      expect(plan, hasLength(60));
      expect({for (final ring in plan) ring.payload}, hasLength(21));
    });

    test('bunyi terakhir jadwal berulang mengingatkan membuka aplikasi', () {
      final plan = planRings(
        [jadwal('a', DateTime(2027, 1, 30, 18), repeat: 'Harian')],
        now,
      );
      const ask = 'Buka Teman Bicara';
      expect(plan.last.notificationSettings.body, contains(ask));
      expect(
        plan.take(13).any((r) => r.notificationSettings.body.contains(ask)),
        isFalse,
      );
      final once = planRings([jadwal('b', DateTime(2027, 1, 30, 18))], now);
      expect(once.single.notificationSettings.body, isNot(contains(ask)));
    });

    test('nada: aset, rekaman, dan berkas yang sudah hilang', () {
      String? sound(String? path) => planRings(
            [jadwal('a', DateTime(2027, 1, 30, 18), sound: path)],
            now,
          ).single.assetAudioPath;
      final file = File('${Directory.systemTemp.path}/tes_nada_teman.m4a')
        ..writeAsBytesSync([0]);
      addTearDown(file.deleteSync);

      expect(sound('audio/kids.mp3'), 'assets/audio/kids.mp3');
      expect(sound(file.path), file.path);
      expect(sound('/tidak/ada.mp3'), defaultAlarmSound);
      expect(sound(null), defaultAlarmSound);
      expect(File(defaultAlarmSound).existsSync(), isTrue);
    });
  });

  group('sync', () {
    late FakeAlarm phone;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      phone = await FakeAlarm.start();
    });

    Future<bool> save(List<Map<String, dynamic>> schedules) async {
      await JadwalService().saveSchedules(schedules);
      return JadwalAlarm.sync();
    }

    test('jadwal berulang yang jamnya sudah lewat hari ini tetap dipasang',
        () async {
      expect(await save([jadwal('a', day(0), repeat: 'Harian')]), isTrue);
      final alarms = await plannedAlarms();
      expect(alarms, hasLength(14));
      expect(alarms.first.dateTime, day(1));
      expect(phone.set.toSet(), {for (final a in alarms) a.id});
    });

    test('memanggil lagi tanpa perubahan tidak memasang ulang apa pun',
        () async {
      await save([jadwal('a', day(1, 6), repeat: 'Mingguan')]);
      phone.set.clear();
      phone.stopped.clear();
      await JadwalAlarm.sync();
      expect(phone.set, isEmpty);
      expect(phone.stopped, isEmpty);
    });

    test('notifikasi memakai ikon yang ada di aplikasi, juga di build rilis',
        () async {
      await save([jadwal('a', day(1, 6))]);
      final look = (await plannedAlarms()).single.notificationSettings;
      const res = 'android/app/src/main/res';
      expect(File('$res/drawable/${look.icon}.xml').existsSync(), isTrue);
      expect(File('$res/raw/keep.xml').readAsStringSync(),
          contains('"@drawable/${look.icon}"'));
      expect(look.iconColor, AppColors.primary);
    });

    test('menghapus jadwal massal membatalkan semua alarmnya saja', () async {
      final keep = jadwal('1798000000000', day(1, 6));
      await save([
        keep,
        for (var i = 0; i < 5; i++)
          jadwal('1798000000001_$i', day(1, 6), repeat: 'Harian'),
      ]);
      expect((await plannedAlarms()).length, greaterThan(50));
      await save([keep]);
      expect((await plannedAlarms()).single.payload, '1798000000000');
    });

    test('alarm dari versi lama diganti, tidak dobel', () async {
      final at = day(1, 6);
      // Versi lama: id dari jam jadwal, tanpa payload.
      await Alarm.set(
        alarmSettings: AlarmSettings(
          id: 1798000,
          dateTime: at,
          volumeSettings: const VolumeSettings.fixed(),
          notificationSettings:
              const NotificationSettings(title: 'JadwalKu: x', body: 'y'),
        ),
      );
      await save([jadwal('1798000000001_0', at)]);
      expect(phone.stopped, contains(1798000));
      expect((await plannedAlarms()).single.payload, '1798000000001_0');
    });

    test('alarm yang sedang berbunyi tidak ikut dimatikan', () async {
      final now = DateTime.now();
      final at = now.subtract(const Duration(seconds: 2));
      final schedule = jadwal('a', at, repeat: 'Harian');
      final due = planRings(
        [schedule],
        at.subtract(const Duration(minutes: 1)),
      ).first;
      await Alarm.set(alarmSettings: due);
      phone
        ..ring(due)
        ..stopped.clear();

      await save([schedule]);
      expect(phone.stopped, isEmpty);
      // Hari-hari berikutnya sudah siap selagi yang ini berbunyi.
      expect((await plannedAlarms()).length, 15);

      // Jadwalnya dihapus: berhenti.
      await save([]);
      expect(phone.stopped, contains(due.id));
      expect(await plannedAlarms(), isEmpty);
    });

    test('satu alarm ditolak HP: dilaporkan, yang lain tetap dipasang',
        () async {
      final schedules = [
        for (var i = 0; i < 3; i++) jadwal('j$i', day(1, 6 + i)),
      ];
      final middle = planRings(schedules, DateTime.now())[1].id;
      phone.refuse = (id) => id == middle;
      expect(await save(schedules), isFalse);
      expect([for (final a in await plannedAlarms()) a.payload], ['j0', 'j2']);

      // Dicoba lagi saat aplikasi dibuka berikutnya.
      phone.refuse = null;
      expect(await JadwalAlarm.sync(), isTrue);
      expect(await plannedAlarms(), hasLength(3));
    });

    test('dua perubahan beruntun: yang terakhir menang', () async {
      await JadwalService().saveSchedules([jadwal('a', day(1, 6))]);
      final first = JadwalAlarm.sync();
      await JadwalService().saveSchedules([]);
      await Future.wait([first, JadwalAlarm.sync()]);
      expect(await plannedAlarms(), isEmpty);
    });
  });
}
