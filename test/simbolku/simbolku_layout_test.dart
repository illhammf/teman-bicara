import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/models/simbol_model.dart';
import 'package:inkusense/pages/simbolku_page.dart';
import 'package:inkusense/widgets/simbol_card.dart';

import '../support/board_page.dart';
import '../support/fake_auth.dart';
import '../support/roboto.dart';

/// Tata letak papan dengan font asli, dari layar kecil sampai huruf terbesar.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await loadRoboto();
    await loadNunito();
  });
  setUp(startBoardBackend);
  tearDown(stopSupabase);

  /// Setiap label tampil utuh: tidak terpotong, dan tidak ada kata yang
  /// patah di tengah.
  void expectLabelsWhole(WidgetTester tester, String where) {
    final labels = find.descendant(
      of: find.byType(SimbolkuPage),
      matching: find.byWidgetPredicate(
        (w) => w is RichText && w.text.toPlainText().contains(RegExp('[a-z]')),
      ),
    );
    for (final element in labels.evaluate()) {
      final paragraph = element.renderObject! as RenderParagraph;
      final text = paragraph.text.toPlainText();
      expect(paragraph.didExceedMaxLines, isFalse, reason: '$where: $text');
      expect(paragraph.size.height,
          greaterThanOrEqualTo(paragraph.textSize.height - 0.5),
          reason: '$where: $text');
      for (final word in RegExp(r'\S+').allMatches(text)) {
        final boxes = paragraph.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        );
        expect(boxes.map((b) => b.top.round()).toSet(), hasLength(1),
            reason: '$where: ${word[0]} patah');
      }
    }
  }

  for (final size in const [Size(320, 568), Size(360, 640), Size(412, 915)]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
          '${size.width.toInt()}×${size.height.toInt()}, huruf ${scale}x', (
        tester,
      ) async {
        await openBoard(tester, size: size, textScale: scale);
        final screen = Offset.zero & size;

        for (final name in ['Semua', 'Kebutuhan', 'Kegiatan', 'Perasaan']) {
          expect(tab(name).hitTestable(), findsOneWidget, reason: name);
          await tapBoard(tester, tab(name));
          expectLabelsWhole(tester, name);

          // Baris kedua bisa berada di luar layar.
          final cards = [
            for (var i = 0; i < 4; i++)
              tester.getRect(find
                  .byWidgetPredicate(
                    (w) => w is SimbolCard && w.card.type == CardType.word,
                    skipOffstage: false,
                  )
                  .at(i)),
          ];
          expect(cards.map((r) => r.top).take(3).toSet(), hasLength(1),
              reason: 'tiga kolom');
          expect(cards[3].top, greaterThan(cards[0].top));
          expect(cards[3].left, cards[0].left);
          // Satu baris utuh terlihat tanpa menggulir.
          expect(cards[2].right, lessThanOrEqualTo(screen.right));
          expect(cards[0].bottom, lessThanOrEqualTo(screen.bottom - 24),
              reason: '$name: baris pertama terlihat');
        }

        // Sampai kartu paling bawah.
        await tapBoard(tester, tab('Semua'));
        await tester.dragUntilVisible(
          card('selesai'),
          find.byType(CustomScrollView),
          const Offset(0, -150),
        );
        await settle(tester);
        expectLabelsWhole(tester, 'Semua, bawah');

        for (final label in ['selesai', 'tenang']) {
          await tapBoard(tester, card(label));
        }
        expectLabelsWhole(tester, 'strip berisi');
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final size in const [Size(360, 800), Size(412, 915)]) {
    testWidgets(
        '${size.width.toInt()}×${size.height.toInt()}: sembilan kartu terlihat '
        'tanpa menggulir', (tester) async {
      await openBoard(tester, size: size);
      for (final label in [
        'makan', 'minum', 'toilet', 'mandi', 'bermain', //
        'tidur', 'senang', 'sedih', 'tolong',
      ]) {
        expect(tester.getRect(card(label)).bottom,
            lessThanOrEqualTo(size.height - 24),
            reason: label);
      }
    });
  }

  testWidgets('semua sasaran ketuk minimal 48 dp', (tester) async {
    await openBoard(tester, size: const Size(320, 568));
    await tapBoard(tester, card('makan'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  });
}
