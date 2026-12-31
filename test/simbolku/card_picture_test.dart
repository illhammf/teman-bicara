import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/models/simbol_model.dart';
import 'package:inkusense/utils/card_images.dart';
import 'package:inkusense/widgets/card_picture.dart';

import '../support/seed_board.dart';

BoardCard _card(String label) => BoardCard(
      id: label,
      type: CardType.word,
      label: label,
      role: CardRole.aksi,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final seedCards = [
    for (final row in seedRows()['communication_cards']!)
      BoardCard.fromRow(row)!,
  ];

  group('gambar bawaan', () {
    test('kartu contoh dari Bu Qori sudah punya gambar', () {
      final withPicture = {
        for (final card in seedCards)
          if (cardImageAsset(card) != null) card.label,
      };
      expect(withPicture,
          {'saya', 'makan', 'minum', 'toilet', 'senang', 'tolong'});
    });

    test('setiap file gambar dipakai tepat satu kartu, dan sebaliknya', () {
      final files = {
        for (final file in Directory('assets/images/kartu').listSync())
          'assets/images/kartu/${file.uri.pathSegments.last}',
      };
      final used = [
        for (final card in seedCards)
          if (cardImageAsset(card) case final asset?) asset,
      ];
      expect(used.toSet(), files);
      expect(used, hasLength(files.length));
    });

    testWidgets('setiap gambar ikut di aplikasi dan bisa dibuka', (
      tester,
    ) async {
      await tester.runAsync(() async {
        for (final card in seedCards) {
          final asset = cardImageAsset(card);
          if (asset == null) continue;
          final data = await rootBundle.load(asset);
          final image =
              await decodeImageFromList(data.buffer.asUint8List());
          expect((image.width, image.height), (384, 384), reason: asset);
          // Sudutnya tembus pandang, supaya warna kartu terlihat.
          final pixels = (await image.toByteData())!;
          expect(pixels.getUint8(3), 0, reason: asset);
        }
      });
    });

    test('huruf besar pada label tidak berpengaruh', () {
      expect(cardImageAsset(_card('Makan')), 'assets/images/kartu/makan.png');
    });

    test('kartu tanpa gambar', () {
      expect(cardImageAsset(_card('naga')), isNull);
    });
  });

  group('CardPicture', () {
    Future<void> show(WidgetTester tester, String label, {String? url}) =>
        tester.pumpWidget(MaterialApp(
          home: Center(
            child: CardPicture(card: _card(label), imageUrl: url, size: 60),
          ),
        ));

    Finder bundled(String name) => find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is ResizeImage &&
        ((w.image as ResizeImage).imageProvider as AssetImage).assetName ==
            'assets/images/kartu/$name.png');

    testWidgets('memakai gambar bawaan, bukan ikon', (tester) async {
      await show(tester, 'makan');
      expect(bundled('makan'), findsOneWidget);
      expect(find.byType(Icon), findsNothing);
      expect(tester.getSize(find.byType(CardPicture)), const Size(60, 60));
    });

    testWidgets('tanpa gambar bawaan memakai ikon', (tester) async {
      await show(tester, 'naga');
      expect(find.byIcon(Icons.category_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('gambar dari server didahulukan; gambar bawaan menunggu', (
      tester,
    ) async {
      final folder = Directory.systemTemp.createTempSync('kartu');
      addTearDown(() => folder.deleteSync(recursive: true));
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (call) async => folder.path,
      );
      await show(tester, 'makan', url: 'https://contoh.test/makan.png');
      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(bundled('makan'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 30));
    });
  });
}
