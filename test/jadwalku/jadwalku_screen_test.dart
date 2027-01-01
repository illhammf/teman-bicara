import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/screens/jadwalku_screen.dart';
import 'package:inkusense/services/backend_status.dart';
import 'package:inkusense/services/jadwal_alarm.dart';
import 'package:inkusense/services/jadwal_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/all_screens.dart';
import '../support/fake_alarm.dart';
import '../support/fake_auth.dart';
import '../support/fake_backend.dart';
import '../support/roboto.dart';

/// Pemilih berkas HP yang selalu mengembalikan [file].
class _PicksFile extends FilePicker {
  _PicksFile(this.file);
  final File file;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async =>
      FilePickerResult([
        PlatformFile(
          name: file.uri.pathSegments.last,
          size: file.lengthSync(),
          path: file.path,
        ),
      ]);
}

void main() {
  late FakeAlarm phone;
  late Directory documents;
  late bool microphoneAllowed;

  setUpAll(() async {
    await loadRoboto();
    await loadNunito();
  });

  setUp(() {
    BackendStatus.isSupabaseAvailable = false;
    SharedPreferences.setMockInitialValues({});
    documents = Directory.systemTemp.createTempSync('jadwalku_tes');
    microphoneAllowed = true;
  });
  tearDown(() => documents.deleteSync(recursive: true));

  void screenTest(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        phone = await FakeAlarm.start();
        answerPlugins(reply: (call) {
          switch (call.method) {
            case 'hasPermission':
              return microphoneAllowed;
            case 'stop':
              return '${documents.path}/rekaman.m4a';
          }
          return null;
        });
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => documents.path,
        );
        tester.view.physicalSize = const Size(824, 2400);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);

        await body(tester);
        await tester.pumpWidget(const SizedBox());
        // Paket record memakai satu antrean untuk semua perekam.
        await play(tester, seconds: 1);
        phone.dispose();
        // Paket audioplayers menunggu sampai 30 detik.
        await tester.pump(const Duration(seconds: 40));
      });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: temanTheme(), home: const JadwalkuScreen()),
    );
    await play(tester, seconds: 2);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await play(tester, seconds: 2);
  }

  Future<void> repeatDaily(WidgetTester tester) async {
    await tap(tester, find.text('Tidak Berulang'));
    await tap(tester, find.text('Ulangi Setiap Hari').last);
  }

  Future<List<Map<String, dynamic>>> saved() => JadwalService().loadSchedules();

  Future<void> store(List<Map<String, dynamic>> schedules) async {
    await JadwalService().saveSchedules(schedules);
    await JadwalAlarm.sync();
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  screenTest('jadwal "setiap hari" dipasang untuk hari-hari berikutnya',
      (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tester.enterText(find.byType(TextField).first, 'Minum obat');
    await repeatDaily(tester);
    await tap(tester, find.text('Simpan jadwal'));

    expect(find.text('Jadwal berhasil ditambahkan!'), findsOneWidget);
    expect((await saved()).single['repeatOption'], 'Harian');
    expect(await plannedAlarms(), hasLength(14));
  });

  screenTest('lima jadwal sekaligus: semua beralarm, dan bisa dihapus',
      (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await repeatDaily(tester);
    await tap(tester, find.text('Buat 5 jadwal sekaligus'));
    final titles = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    for (var i = 0; i < 5; i++) {
      await tester.enterText(titles.at(i), 'Kegiatan $i');
    }
    await tap(tester, find.text('Simpan 5 jadwal'));
    expect(find.text('5 jadwal berhasil ditambahkan!'), findsOneWidget);
    expect({for (final a in await plannedAlarms()) a.payload}, hasLength(5));

    await tester.drag(find.text('Kegiatan 2'), const Offset(-600, 0));
    await play(tester, seconds: 1);
    await tap(tester, find.text('Hapus semua'));
    final left = await saved();
    expect([for (final s in left) s['title']],
        ['Kegiatan 0', 'Kegiatan 1', 'Kegiatan 3', 'Kegiatan 4']);
    expect({for (final a in await plannedAlarms()) a.payload},
        {for (final s in left) s['id']});
  });

  screenTest('lima jadwal tanpa isi: diberi tahu, bukan diam', (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tap(tester, find.text('Buat 5 jadwal sekaligus'));
    await tap(tester, find.text('Simpan 5 jadwal'));
    expect(find.text('Belum ada kegiatan yang diisi.'), findsOneWidget);
    expect(await saved(), isEmpty);
  });

  screenTest('"Hari ini saja" tersimpan dan alarm hari ini dibatalkan',
      (tester) async {
    await store([
      {
        'id': '1798000000000',
        'title': 'Mandi',
        'dateTime': DateTime(now.year, now.month, now.day - 3, 23, 59),
        'repeatOption': 'Harian',
        'hiddenDates': <String>[],
      },
    ]);
    expect((await plannedAlarms()).first.dateTime.day, now.day);

    await open(tester);
    await tester.drag(find.text('Mandi'), const Offset(-600, 0));
    await play(tester, seconds: 1);
    await tap(tester, find.text('Hari ini saja'));

    expect(find.text('Mandi'), findsNothing);
    expect((await saved()).single['hiddenDates'], [today.toIso8601String()]);
    expect((await plannedAlarms()).first.dateTime,
        DateTime(now.year, now.month, now.day + 1, 23, 59));
  });

  screenTest('jam yang sudah lewat: diberi tahu bahwa tidak ada alarm',
      (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tester.enterText(find.byType(TextField).first, 'Kemarin');
    await tap(tester, find.byIcon(Icons.calendar_today_rounded));
    await tap(tester, find.byIcon(Icons.edit_outlined));
    final past = today.subtract(const Duration(days: 1));
    await tester.enterText(
      find.byType(TextField).last,
      '${past.month}/${past.day}/${past.year}',
    );
    await tap(tester, find.text('OK'));
    await tap(tester, find.text('Simpan jadwal'));

    expect(find.textContaining('jamnya sudah lewat'), findsOneWidget);
    expect(await saved(), hasLength(1));
    expect(await plannedAlarms(), isEmpty);
  });

  screenTest('alarm ditolak HP: jadwal tetap tersimpan dan diberi tahu',
      (tester) async {
    phone.refuse = (_) => true;
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tester.enterText(find.byType(TextField).first, 'Belajar');
    await tap(tester, find.text('Simpan jadwal'));
    expect(find.textContaining('alarmnya gagal dipasang'), findsOneWidget);
    expect(await saved(), hasLength(1));
  });

  screenTest('pemilih jam: "Batal" tidak mengubah jam', (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    final clock = find.descendant(
      of: find.widgetWithText(InputDecorator, 'Jam'),
      matching: find.textContaining(':'),
    );
    final before = tester.widget<Text>(clock).data;

    await tap(tester, find.byIcon(Icons.access_time_rounded));
    await tester.drag(
      find.byType(CupertinoDatePicker),
      const Offset(0, -80),
    );
    await play(tester, seconds: 1);
    await tap(tester, find.text('Batal'));
    expect(tester.widget<Text>(clock).data, before);
  });

  screenTest('rekaman yang masih berjalan ikut tersimpan', (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tester.enterText(find.byType(TextField).first, 'Tidur');
    await tap(tester, find.byIcon(Icons.mic_rounded));
    expect(find.text('Sedang merekam…'), findsOneWidget);
    File('${documents.path}/rekaman.m4a').writeAsBytesSync([0]);
    await tap(tester, find.text('Simpan jadwal'));

    final schedule = (await saved()).single;
    expect(schedule['ringtoneType'], 'custom_voice');
    expect((await plannedAlarms()).single.assetAudioPath,
        '${documents.path}/rekaman.m4a');
  });

  screenTest('mikrofon ditolak: ada penjelasan, bukan diam', (tester) async {
    microphoneAllowed = false;
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tap(tester, find.byIcon(Icons.mic_rounded));
    expect(find.text('Mikrofon belum diizinkan'), findsOneWidget);
    await tap(tester, find.text('Nanti saja'));
  });

  screenTest('"Kosongkan" juga menghapus rekaman', (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tap(tester, find.byIcon(Icons.mic_rounded));
    final recording = File('${documents.path}/rekaman.m4a')
      ..writeAsBytesSync([0]);
    await tap(tester, find.byIcon(Icons.stop_rounded));
    expect(find.text('Suara berhasil direkam'), findsOneWidget);
    await tap(tester, find.text('Kosongkan'));
    expect(find.text('Suara berhasil direkam'), findsNothing);
    expect(recording.existsSync(), isFalse);
  });

  screenTest('musik dari HP: disalin, supaya tidak hilang bersama cache',
      (tester) async {
    final cache = Directory.systemTemp.createTempSync('cache_tes');
    addTearDown(() {
      if (cache.existsSync()) cache.deleteSync(recursive: true);
    });
    final song = File('${cache.path}/lagu.mp3')..writeAsBytesSync([1, 2, 3]);
    FilePicker.platform = _PicksFile(song);

    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tester.enterText(find.byType(TextField).first, 'Bermain');
    await tap(tester, find.byIcon(Icons.music_note_outlined));
    await tap(tester, find.text('Musik saya'));
    await tap(tester, find.text('Pilih musik dari HP'));
    expect(find.text('Pilih nada dering'), findsNothing);
    expect(find.text('🎵 lagu.mp3'), findsOneWidget);
    await tap(tester, find.text('Simpan jadwal'));

    // Android boleh menghapus cache kapan saja.
    cache.deleteSync(recursive: true);
    final sound = (await plannedAlarms()).single.assetAudioPath!;
    expect(sound, startsWith(documents.path));
    expect(File(sound).readAsBytesSync(), [1, 2, 3]);
  });

  screenTest('mendengarkan nada: ada tombol berhenti, dan berhenti sendiri',
      (tester) async {
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tap(tester, find.byIcon(Icons.music_note_outlined));
    await tester.tap(find.byTooltip('Dengarkan').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byTooltip('Hentikan'), findsOneWidget);

    // Nada kedua tidak ikut dihentikan pengatur waktu nada pertama.
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byTooltip('Dengarkan').first);
    await tester.pump(const Duration(seconds: 3));
    expect(find.byTooltip('Hentikan'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.byTooltip('Hentikan'), findsNothing);
  });

  screenTest('tamu: jadwal tunggal dan lima jadwal sama-sama ditolak',
      (tester) async {
    await tester.runAsync(() async {
      await startSupabase(FakeBackend());
      await signInGuest();
    });
    await open(tester);
    await tap(tester, find.text('Tambah'));
    await tap(tester, find.text('Buat 5 jadwal sekaligus'));
    expect(find.text('Simpan 5 jadwal'), findsNothing);
    expect(
      find.textContaining('Tamu tidak dapat menyimpan jadwal'),
      findsOneWidget,
    );
  });
}
