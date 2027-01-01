import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/main.dart' show InkuSenseApp;
import 'package:inkusense/screens/alarm_ring_screen.dart';
import 'package:inkusense/services/alarm_ring_listener.dart';
import 'package:inkusense/services/jadwal_alarm.dart';
import 'package:inkusense/services/jadwal_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_alarm.dart';
import '../support/fake_tts.dart';

void main() {
  late FakeAlarm phone;
  late FakeTts tts;

  /// Plugin alarm memakai timer, jadi dibereskan sebelum tes selesai.
  void ringTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        SharedPreferences.setMockInitialValues({});
        tts = FakeTts(tester);
        phone = await FakeAlarm.start();
        await body(tester);
        await tester.pumpWidget(const SizedBox());
        phone.dispose();
        await tester.pump(const Duration(seconds: 10));
      });

  /// Jadwal yang alarmnya baru saja waktunya, sudah terpasang di HP.
  Future<AlarmSettings> dueAlarm(
    String id, {
    String title = 'Sikat gigi',
    String type = 'asset',
  }) async {
    final at = DateTime.now().subtract(const Duration(seconds: 1));
    final schedules = await JadwalService().loadSchedules();
    final schedule = {
      'id': id,
      'title': title,
      'dateTime': at,
      'repeatOption': 'Harian',
      'hiddenDates': <String>[],
      'ringtoneType': type,
    };
    await JadwalService().saveSchedules([...schedules, schedule]);
    final alarm = planRings(
      [schedule],
      at.subtract(const Duration(minutes: 1)),
    ).first;
    await Alarm.set(alarmSettings: alarm);
    return alarm;
  }

  Future<void> openApp(WidgetTester tester) async {
    final navigator = GlobalKey<NavigatorState>();
    final listener = listenForRingingAlarms(navigator);
    addTearDown(listener.cancel);
    await tester.pumpWidget(MaterialApp(
      theme: temanTheme(),
      navigatorKey: navigator,
      home: const Scaffold(body: Text('Beranda')),
    ));
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  ringTest('jadwal dari "5 jadwal sekaligus" membuka layar alarmnya',
      (tester) async {
    final alarm = await dueAlarm('1798000000001_3', title: 'Makan siang');
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    expect(find.text('Makan siang'), findsOneWidget);

    await tester.tap(find.text('Oke, siap!'));
    await settle(tester);
    expect(phone.stopped.last, alarm.id);
    expect(find.byType(AlarmRingScreen), findsNothing);
    expect(find.text('Beranda'), findsOneWidget);
  });

  ringTest('alarm sudah berbunyi sebelum aplikasi dibuka', (tester) async {
    final alarm = await dueAlarm('a');
    phone.ring(alarm);
    await tester.pumpWidget(const InkuSenseApp());
    await settle(tester);
    expect(find.byType(AlarmRingScreen), findsOneWidget);
    expect(find.text('Sikat gigi'), findsOneWidget);
  });

  ringTest('saat berbunyi, alarm hari-hari berikutnya langsung disiapkan',
      (tester) async {
    final alarm = await dueAlarm('a');
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    final next = [
      for (final a in await plannedAlarms())
        if (a.id != alarm.id) a,
    ];
    expect(next, hasLength(14));
    expect(
        (next.first.dateTime.difference(alarm.dateTime).inMinutes / 60).round(),
        24);
  });

  ringTest('"Oke" di notifikasi juga menutup layar alarm', (tester) async {
    final alarm = await dueAlarm('a');
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    expect(find.byType(AlarmRingScreen), findsOneWidget);
    await phone.stopFromNotification(alarm.id);
    await settle(tester);
    expect(find.byType(AlarmRingScreen), findsNothing);
  });

  ringTest('dua alarm bersamaan: masing-masing punya layar sendiri',
      (tester) async {
    final first = await dueAlarm('a', title: 'Mandi');
    final second = await dueAlarm('b', title: 'Sarapan');
    await openApp(tester);
    phone.ring(first);
    await settle(tester);
    phone.ring(second);
    await settle(tester);
    expect(find.text('Sarapan'), findsOneWidget);

    // Yang di belakang berhenti lebih dulu; yang di depan tetap.
    await phone.stopFromNotification(first.id);
    await settle(tester);
    expect(find.text('Sarapan'), findsOneWidget);
    await tester.tap(find.text('Oke, siap!'));
    await settle(tester);
    expect(find.text('Beranda'), findsOneWidget);
  });

  ringTest('tombol kembali HP tidak menyembunyikan alarm yang berbunyi',
      (tester) async {
    final alarm = await dueAlarm('a');
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(AlarmRingScreen), findsOneWidget);
  });

  ringTest('alarm dari versi lama: layar tetap muncul agar bisa dimatikan',
      (tester) async {
    // Versi lama tidak menyimpan id jadwal di alarmnya.
    final alarm = AlarmSettings(
      id: 77,
      dateTime: DateTime.now().subtract(const Duration(seconds: 1)),
      volumeSettings: const VolumeSettings.fixed(),
      notificationSettings: const NotificationSettings(
        title: 'JadwalKu: Belajar',
        body: '',
      ),
    );
    await Alarm.set(alarmSettings: alarm);
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    expect(find.text('Belajar'), findsOneWidget);
    await tester.tap(find.text('Oke, siap!'));
    await settle(tester);
    expect(phone.stopped.last, 77);
  });

  ringTest('dibacakan setelah satu detik', (tester) async {
    final alarm = await dueAlarm('a', title: 'Mandi');
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    expect(tts.spoken, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(tts.spoken, ['Waktunya untuk Mandi!']);
  });

  ringTest('dimatikan sebelum satu detik: tidak jadi dibacakan',
      (tester) async {
    final alarm = await dueAlarm('a', title: 'Mandi');
    await openApp(tester);
    phone.ring(alarm);
    await settle(tester);
    await tester.tap(find.text('Oke, siap!'));
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(tts.spoken, isEmpty);
  });

  ringTest('rekaman suara sendiri tidak ditimpa suara robot', (tester) async {
    final alarm = await dueAlarm('a', type: 'custom_voice');
    await openApp(tester);
    phone.ring(alarm);
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(tts.spoken, isEmpty);
  });
}
