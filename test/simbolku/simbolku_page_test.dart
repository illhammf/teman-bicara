import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/card_role_colors.dart';
import 'package:inkusense/services/simbolku_service.dart';
import 'package:inkusense/services/sound_fx.dart';
import 'package:inkusense/widgets/category_chip.dart';
import 'package:inkusense/widgets/sentence_strip.dart';

import '../support/board_page.dart';
import '../support/fake_auth.dart';
import '../support/fake_backend.dart';
import '../support/fake_tts.dart';
import '../support/roboto.dart';

const _offline = 'Tidak tersambung. Memakai kartu yang tersimpan di HP.';
const _stale =
    'Kartu terbaru belum tersedia. Memakai kartu yang tersimpan di HP.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBackend server;
  late FakeTts tts;

  setUpAll(loadRoboto);
  setUp(() async => server = await startBoardBackend());
  tearDown(stopSupabase);

  /// Papan lengkap tersimpan di HP dari kunjungan sebelumnya.
  Future<void> fillCache(WidgetTester tester) =>
      tester.runAsync(SimbolkuService().refresh);

  group('kalimat', () {
    testWidgets('yang diucapkan sama dengan yang disimpan', (tester) async {
      tts = await openBoard(tester);
      await tapBoard(tester, card('toilet'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(tts.spoken, ['saya mau ke toilet']);

      // Simpan tidak otomatis.
      expect(server.events, isEmpty);
      await tapBoard(tester, find.text('Simpan'));
      expect(server.events.single['text_content'], 'saya mau ke toilet');
      expect(server.events.single['kind'], 'symbol_sentence');
      expect(server.events.single['child_id'], 'c1');
      expect(find.text('Tersimpan ke Riwayat Budi.'), findsOneWidget);
      expect(tts.spoken, hasLength(1));
    });

    testWidgets('mengetuk kartu kata hanya menyusun, tidak berbicara', (
      tester,
    ) async {
      tts = await openBoard(tester);
      expect(stripTexts(tester), ['saya', 'mau']);
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, card('senang'));
      expect(stripTexts(tester), ['saya', 'mau', 'makan', 'senang']);
      expect(tts.spoken, isEmpty);
    });

    testWidgets('kartu kata berbunyi; ungkapan langsung bicara saja', (
      tester,
    ) async {
      final played = <Sfx>[];
      SoundFx.recorder = played.add;
      addTearDown(() => SoundFx.recorder = null);
      tts = await openBoard(tester);
      expect(played, isEmpty);
      await tapBoard(tester, card('makan'));
      expect(played, [Sfx.ketuk]);
      await tapBoard(tester, card('Tolong bantu saya'));
      expect(played, [Sfx.ketuk]);
      expect(tts.spoken, ['Tolong bantu saya']);
    });

    testWidgets('mengetuk kartu hanya membangun ulang strip, bukan grid', (
      tester,
    ) async {
      tts = await openBoard(tester);
      final before = tester.widget(card('minum'));
      await tapBoard(tester, card('makan'));
      expect(stripTexts(tester), contains('makan'));
      expect(tester.widget(card('minum')), same(before));
    });

    testWidgets('ungkapan langsung diucapkan utuh dan bisa disimpan', (
      tester,
    ) async {
      tts = await openBoard(tester);
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, card('Tolong bantu saya'));
      expect(tts.spoken, ['Tolong bantu saya']);
      expect(stripTexts(tester), ['Tolong bantu saya']);

      await tapBoard(tester, find.text('Simpan'));
      expect(server.events.single['text_content'], 'Tolong bantu saya');

      await tapBoard(tester, card('minum'));
      expect(stripTexts(tester), ['saya', 'mau', 'minum']);
    });

    testWidgets('pembuka dihapus dengan ×, muncul lagi setelah Kosongkan', (
      tester,
    ) async {
      tts = await openBoard(tester);
      await tapBoard(tester, find.byTooltip('Hapus pembuka'));
      expect(stripTexts(tester), isNot(contains('saya')));
      await tapBoard(tester, tab('Perasaan'));
      expect(stripTexts(tester), isNot(contains('merasa')));
      await tapBoard(tester, card('senang'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(tts.spoken, ['senang']);

      await tapBoard(tester, find.byTooltip('Kosongkan'));
      expect(stripTexts(tester), ['saya', 'merasa']);
    });

    testWidgets('hapus kartu terakhir', (tester) async {
      tts = await openBoard(tester);
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, card('minum'));
      await tapBoard(tester, find.byTooltip('Hapus kartu terakhir'));
      expect(stripTexts(tester), ['saya', 'mau', 'makan']);
    });

    testWidgets('hanya pembuka: tidak diucapkan dan tidak disimpan', (
      tester,
    ) async {
      tts = await openBoard(tester);
      for (final label in ['Ucapkan', 'Simpan']) {
        await tapBoard(tester, find.text(label));
        expect(find.text('Pilih kartu dulu.'), findsOneWidget, reason: label);
      }
      expect(tts.spoken, isEmpty);
      expect(server.to('POST', 'communication_events'), isEmpty);
    });

    testWidgets('kartu terbaru selalu terlihat di strip yang panjang', (
      tester,
    ) async {
      tts = await openBoard(tester);
      final strip = tester.getRect(find.byType(SentenceStrip));
      for (final label in ['makan', 'minum', 'toilet', 'mandi', 'bermain']) {
        await tapBoard(tester, card(label));
        final newest = tester.getRect(find.descendant(
          of: find.byType(SentenceStrip),
          matching: find.text(label),
        ));
        expect(newest.left, greaterThanOrEqualTo(strip.left), reason: label);
        expect(newest.right, lessThanOrEqualTo(strip.right), reason: label);
      }
    });

    testWidgets('Simpan nonaktif selama menyimpan', (tester) async {
      tts = await openBoard(tester);
      await tapBoard(tester, card('makan'));
      server.holdSave = Completer();
      await tapBoard(tester, find.text('Simpan'));
      await tapBoard(tester, find.text('Simpan'));
      server.holdSave!.complete();
      await settle(tester);
      expect(server.to('POST', 'communication_events'), hasLength(1));
      server.holdSave = null;
      await tapBoard(tester, find.text('Simpan'));
      expect(server.to('POST', 'communication_events'), hasLength(2));
    });
  });

  group('suara', () {
    testWidgets('gagal: pesan jelas dan strip tidak berubah', (tester) async {
      tts = await openBoard(tester);
      tts.mode = TtsMode.error;
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(
        find.text('Suara tidak keluar. Periksa volume dan pengaturan '
            'Text-to-speech di HP, lalu coba lagi.'),
        findsOneWidget,
      );
      expect(stripTexts(tester), ['saya', 'mau', 'makan']);
    });

    testWidgets('mesin suara tidak menjawab', (tester) async {
      tts = await openBoard(tester);
      tts.mode = TtsMode.silent;
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(find.byType(SnackBar), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      expect(
        find.text('Mesin suara HP tidak menjawab. Pastikan aplikasi '
            'Text-to-speech terpasang dan aktif, lalu coba lagi.'),
        findsOneWidget,
      );
    });

    testWidgets('tanpa suara Indonesia: diberi tahu sekali saja', (
      tester,
    ) async {
      tts = await openBoard(tester);
      tts
        ..voices = []
        ..languageAvailable = false;
      const message = 'Suara Bahasa Indonesia belum terpasang, jadi '
          'pengucapannya bisa berbeda.';
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(find.text(message), findsOneWidget);

      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
      await tapBoard(tester, find.text('Ucapkan'));
      expect(tts.spoken, hasLength(2));
      expect(find.text(message), findsNothing);
    });
  });

  group('isi papan', () {
    testWidgets('Semua berisi 30 kartu tanpa duplikat; tidak ada pencarian', (
      tester,
    ) async {
      tts = await openBoard(tester, size: const Size(412, 3000));
      expect(find.text('SimbolKu'), findsOneWidget);
      expect(gridLabels(tester), hasLength(30));
      expect(gridLabels(tester).toSet(), hasLength(30));
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('empat tab dengan isinya', (tester) async {
      tts = await openBoard(tester, size: const Size(412, 3000));
      expect(
        [
          for (final chip
              in tester.widgetList<CategoryChip>(find.byType(CategoryChip)))
            chip.label,
        ],
        ['Semua', 'Kebutuhan', 'Kegiatan', 'Perasaan'],
      );
      for (final (name, count) in [
        ('Kebutuhan', 14),
        ('Kegiatan', 13),
        ('Perasaan', 9),
        ('Semua', 30),
      ]) {
        await tapBoard(tester, tab(name));
        expect(gridLabels(tester), hasLength(count), reason: name);
        // K1: ungkapan cepat ada di setiap tab.
        for (final phrase in [
          'Saya ingin ditemani',
          'Saya butuh istirahat',
          'Tolong bantu saya',
        ]) {
          expect(card(phrase), findsOneWidget, reason: '$name: $phrase');
        }
      }
    });

    testWidgets('warna kartu sama di semua tab', (tester) async {
      tts = await openBoard(tester, size: const Size(412, 3000));
      Color colorOf(String label) => tester
          .widget<Material>(find
              .descendant(of: card(label), matching: find.byType(Material))
              .first)
          .color!;
      for (final name in ['Semua', 'Kebutuhan', 'Perasaan']) {
        await tapBoard(tester, tab(name));
        expect(colorOf('sakit'), CardRoleColors.light.perasaan, reason: name);
      }
      await tapBoard(tester, tab('Kebutuhan'));
      expect(colorOf('makan'), CardRoleColors.light.aksi);
      expect(colorOf('toilet'), CardRoleColors.light.benda);
      expect(colorOf('tolong'), CardRoleColors.light.sosial);
    });

    testWidgets('posisi tab tidak bergeser saat berganti tab', (tester) async {
      tts = await openBoard(tester, size: const Size(360, 640));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
      await settle(tester);
      final before = tester.getTopLeft(tab('Kebutuhan'));
      await tapBoard(tester, tab('Kegiatan'));
      expect(tester.getTopLeft(tab('Kebutuhan')), before);
      // Kartu pertama tab baru langsung terlihat.
      expect(card('bangun').hitTestable(), findsOneWidget);
    });

    testWidgets('pembaca layar: kartu dan tab terpilih', (tester) async {
      final handle = tester.ensureSemantics();
      tts = await openBoard(tester);
      expect(
        tester.getSemantics(card('makan')),
        isSemantics(label: 'makan', isButton: true, hasTapAction: true),
      );
      await tapBoard(tester, tab('Kebutuhan'));
      expect(
        tester.getSemantics(tab('Kebutuhan')),
        isSemantics(label: 'Kebutuhan', isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(tab('Semua')),
        isSemantics(label: 'Semua', isButton: true, isSelected: false),
      );
      handle.dispose();
    });

    testWidgets(
        'gambar dari bucket content; gambar bawaan tampil bila gagal dimuat', (
      tester,
    ) async {
      // Penyimpanan gambar sungguhan di folder sementara. `flutter test`
      // menjawab semua permintaan HTTP dengan 400.
      final folder = Directory.systemTemp.createTempSync('papan');
      addTearDown(() => folder.deleteSync(recursive: true));
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => folder.path,
      );
      server.boardRows['communication_cards']!
          .firstWhere((c) => c['label'] == 'mandi')['image_path'] =
          'cards/mandi.png';
      tts = await openBoard(tester);
      await settle(tester);
      final mandi = card('mandi');
      expect(
        tester
            .widget<CachedNetworkImage>(find.descendant(
              of: mandi,
              matching: find.byType(CachedNetworkImage),
            ))
            .imageUrl,
        endsWith('/content/cards/mandi.png'),
      );
      expect(
        find.descendant(
          of: mandi,
          matching: find.byWidgetPredicate((w) => switch (w) {
                Image(image: ResizeImage(imageProvider: final AssetImage i)) =>
                  i.assetName == 'assets/images/kartu/mandi.png',
                _ => false,
              }),
        ),
        findsOneWidget,
      );
      // Penyimpanan gambar membersihkan diri 10 detik setelah dipakai.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    });
  });

  group('keadaan layar', () {
    testWidgets('memuat tanpa cache', (tester) async {
      server.holdBoard = Completer();
      tts = await openBoard(tester, loading: true);
      expect(find.text('Memuat kartu…'), findsOneWidget);
      server.holdBoard!.complete();
      await settle(tester);
      expect(card('makan'), findsOneWidget);
      expect(find.text('Memuat kartu…'), findsNothing);
    });

    testWidgets('cache tampil langsung walau server belum menjawab', (
      tester,
    ) async {
      await fillCache(tester);
      server.holdBoard = Completer();
      tts = await openBoard(tester);
      expect(card('makan'), findsOneWidget);
      expect(find.text('Memuat kartu…'), findsNothing);
      server.holdBoard!.complete();
      await settle(tester);
      expect(find.text(_offline), findsNothing);
    });

    testWidgets('offline dengan cache', (tester) async {
      await fillCache(tester);
      server.boardOffline = true;
      tts = await openBoard(tester);
      expect(find.text(_offline), findsOneWidget);
      expect(card('makan'), findsOneWidget);
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(tts.spoken, ['saya mau makan']);
    });

    testWidgets('server kosong atau tidak lengkap, ada cache', (tester) async {
      await fillCache(tester);
      server.boardRows = {};
      tts = await openBoard(tester);
      expect(find.text(_stale), findsOneWidget);
      expect(card('makan'), findsOneWidget);
    });

    testWidgets('gagal tanpa cache, lalu Coba lagi berhasil', (tester) async {
      server.boardOffline = true;
      tts = await openBoard(tester);
      expect(
        find.text('Kartu belum bisa dimuat. Periksa koneksi internet.'),
        findsOneWidget,
      );
      expect(wordCards, findsNothing);

      await tapBoard(tester, find.text('Coba lagi'));
      expect(find.text('Coba lagi'), findsOneWidget);

      server.boardOffline = false;
      await tapBoard(tester, find.text('Coba lagi'));
      expect(card('makan'), findsOneWidget);
      expect(find.text('Coba lagi'), findsNothing);
    });

    testWidgets('server kosong tanpa cache', (tester) async {
      server.boardRows = {};
      tts = await openBoard(tester);
      expect(find.text('Belum ada kartu.'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
    });

    testWidgets('papan tidak lengkap tanpa cache tetap bisa dipakai', (
      tester,
    ) async {
      server.boardRows['starter_sequences'] = [];
      tts = await openBoard(tester);
      expect(
        find.text('Sebagian kartu belum tersedia. '
            'Kalimat bisa tampil tanpa pembuka.'),
        findsOneWidget,
      );
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, find.text('Ucapkan'));
      expect(tts.spoken, ['makan']);
    });

    testWidgets('papan baru tidak dipasang saat kalimat sedang disusun', (
      tester,
    ) async {
      await fillCache(tester);
      server
        ..boardRows['communication_cards']!
            .removeWhere((c) => c['label'] == 'makan')
        ..holdBoard = Completer();
      tts = await openBoard(tester);
      await tapBoard(tester, card('minum'));
      server.holdBoard!.complete();
      await settle(tester);
      expect(card('makan'), findsOneWidget);
      expect(stripTexts(tester), ['saya', 'mau', 'minum']);

      // Tersimpan, dan dipakai saat dibuka lagi.
      await tester.pumpWidget(const SizedBox());
      server.boardOffline = true;
      tts = await openBoard(tester);
      expect(card('makan'), findsNothing);
      expect(card('minum'), findsOneWidget);
    });

    testWidgets('papan baru dipasang bila strip belum disentuh', (
      tester,
    ) async {
      await fillCache(tester);
      server
        ..boardRows['communication_cards']!
            .removeWhere((c) => c['label'] == 'makan')
        ..holdBoard = Completer();
      tts = await openBoard(tester);
      await tapBoard(tester, tab('Kegiatan'));
      server.holdBoard!.complete();
      await settle(tester);
      expect(card('makan'), findsNothing);
      // Tab yang sedang dibuka tidak berpindah.
      expect(gridLabels(tester).first, 'bangun');
    });

    testWidgets('halaman ditutup saat memuat, berbicara, atau menyimpan', (
      tester,
    ) async {
      server.holdBoard = Completer();
      tts = await openBoard(tester, loading: true);
      await tester.pumpWidget(const SizedBox());
      server.holdBoard!.complete();
      await settle(tester);

      tts = await openBoard(tester);
      tts.mode = TtsMode.silent;
      await tapBoard(tester, card('makan'));
      await tapBoard(tester, find.text('Ucapkan'));
      server.holdSave = Completer();
      await tapBoard(tester, find.text('Simpan'));
      tts.calls.clear();
      await tester.pumpWidget(const SizedBox());
      expect(tts.methods, ['stop']);
      server.holdSave!.complete();
      await tester.pump(const Duration(seconds: 6));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  });
}
