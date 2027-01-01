import 'package:alarm/alarm.dart';
// Kode kabel plugin; hanya dipakai untuk berpura-pura menjadi sisi Android.
// ignore: implementation_imports
import 'package:alarm/src/alarm_trigger_api_impl.dart';
// ignore: implementation_imports
import 'package:alarm/src/generated/platform_bindings.g.dart';
import 'package:alarm/service/alarm_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sisi Android palsu untuk plugin `alarm`. Kode Dart plugin-nya asli.
class FakeAlarm {
  FakeAlarm._();

  /// Alarm yang dipasang dan dihentikan di HP, berurutan.
  final set = <int>[];
  final stopped = <int>[];

  /// Alarm yang sedang berbunyi menurut HP.
  final ringing = <int>{};

  /// Alarm yang ditolak HP. Null = semua diterima.
  bool Function(int id)? refuse;

  static Future<FakeAlarm> start() async {
    final fake = FakeAlarm._();
    AlarmStorage.resetForTesting();
    AlarmTriggerApiImpl.resetForTesting();
    Alarm.resetForTesting();
    fake
      .._answer('getPendingAlarmEvents', (_) => <AlarmEventWire>[])
      .._answer('acknowledgeAlarmEvent', (_) => null)
      .._answer('setAlarm', (args) {
        final id = (args!.first! as AlarmSettingsWire).id;
        if (fake.refuse?.call(id) ?? false) throw StateError('ditolak');
        fake.set.add(id);
        return null;
      })
      .._answer('stopAlarm', (args) {
        final id = args!.first! as int;
        fake.stopped.add(id);
        fake.ringing.remove(id);
        return null;
      })
      .._answer('isRinging', (args) => fake.ringing.contains(args?.first))
      .._answer(
        'getAlarmState',
        (args) => fake.ringing.contains(args!.first)
            ? AlarmStateWire.ringing
            : AlarmStateWire.inactive,
      );
    await Alarm.init();
    addTearDown(fake.dispose);
    return fake;
  }

  void _answer(String name, Object? Function(List<Object?>? args) reply) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
      BasicMessageChannel(
        'dev.flutter.pigeon.alarm.AlarmApi.$name',
        AlarmApi.pigeonChannelCodec,
      ),
      (message) async {
        try {
          return <Object?>[reply(message as List<Object?>?)];
        } on StateError catch (e) {
          return <Object?>['1', e.message, null];
        }
      },
    );
  }

  /// "Oke" ditekan di notifikasi, bukan di aplikasi.
  Future<void> stopFromNotification(int id) async {
    ringing.remove(id);
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      'dev.flutter.pigeon.alarm.AlarmTriggerApi.alarmStopped',
      AlarmTriggerApi.pigeonChannelCodec.encodeMessage(<Object?>[id]),
      (_) {},
    );
  }

  /// HP mulai membunyikan [alarm].
  void ring(AlarmSettings alarm) {
    ringing.add(alarm.id);
    Alarm.alarmRang(alarm);
  }

  /// Plugin memeriksa jam tiap 200 ms selama ada alarm terpasang. Di
  /// `testWidgets`, panggil sebelum tes selesai.
  void dispose() {
    Alarm.resetForTesting();
    AlarmStorage.resetForTesting();
  }
}

/// Alarm terpasang, dari yang paling dekat.
Future<List<AlarmSettings>> plannedAlarms() async =>
    (await Alarm.getAlarms())..sort((a, b) => a.dateTime.compareTo(b.dateTime));
