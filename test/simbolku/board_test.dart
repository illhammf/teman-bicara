import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/models/simbol_model.dart';

import '../support/seed_board.dart';

void main() {
  Board build([void Function(Map<String, List<Map<String, dynamic>>>)? edit]) {
    final rows = seedRows();
    edit?.call(rows);
    return Board.fromRows(
      categories: rows['card_categories']!,
      cards: rows['communication_cards']!,
      links: rows['card_category_links']!,
      starters: rows['starter_sequences']!,
    );
  }

  BoardCard card(Board board, String label) =>
      board.wordsIn(null).firstWhere((c) => c.label == label);

  List<String> labels(Iterable<BoardCard> cards) =>
      [for (final c in cards) c.label];

  test('seed terbaca lengkap', () {
    expect(
      seedRows().map((table, rows) => MapEntry(table, rows.length)),
      {
        'card_categories': 3,
        'communication_cards': 36,
        'card_category_links': 39,
        'starter_sequences': 4,
      },
    );
  });

  test('jumlah kartu per tab; di Semua tidak ada duplikat', () {
    final board = build();
    expect(board.categories.map((c) => c.name),
        ['Kebutuhan', 'Kegiatan', 'Perasaan']);
    expect(board.wordsIn(kebutuhan), hasLength(14));
    expect(board.wordsIn(kegiatan), hasLength(13));
    expect(board.wordsIn(perasaan), hasLength(9));

    final all = board.wordsIn(null);
    expect(all, hasLength(30));
    expect(all.map((c) => c.id).toSet(), hasLength(30));
    expect(all.every((c) => c.type == CardType.word), isTrue);
  });

  test('urutan mengikuti mockup dan sort_order, bukan urutan jawaban server',
      () {
    final board = build((rows) {
      for (final table in rows.keys) {
        rows[table] = rows[table]!.reversed.toList();
      }
    });
    expect(labels(board.wordsIn(null).take(9)), [
      'makan', 'minum', 'toilet', 'mandi', 'bermain', //
      'tidur', 'senang', 'sedih', 'tolong',
    ]);
    expect(labels(board.wordsIn(kebutuhan).take(3)),
        ['lapar', 'makan', 'minum']);
    expect(labels(board.phrases), [
      'Saya ingin ditemani',
      'Saya butuh istirahat',
      'Tolong bantu saya',
    ]);
    expect(board.categories.first.slug, 'kebutuhan');
    expect(labels(board.starterCards(StarterKey.mau)), ['saya', 'mau']);
    expect(labels(board.starterCards(StarterKey.merasa)), ['saya', 'merasa']);
    expect(board.starterCards(StarterKey.none), isEmpty);
  });

  test('pembuka efektif per kartu dan tab', () {
    final board = build();
    StarterKey of(String label, String? tab) =>
        board.starterFor(card(board, label), tab);

    expect(of('makan', kebutuhan), StarterKey.mau);
    expect(of('sakit', kebutuhan), StarterKey.merasa);
    expect(of('senang', perasaan), StarterKey.merasa);
    expect(of('tolong', kebutuhan), StarterKey.none);
    // Semua: kategori pertama kartu menurut urutan kategori.
    expect(of('istirahat', null), StarterKey.mau);
    expect(of('senang', null), StarterKey.merasa);
    expect(of('tolong', null), StarterKey.none);
  });

  test('spoken_text dipakai bila ada', () {
    final board = build();
    expect(card(board, 'toilet').speech, 'ke toilet');
    expect(card(board, 'BAB').speech, 'buang air besar');
    expect(card(board, 'makan').speech, 'makan');
  });

  test('data cacat sebagian tidak menggagalkan papan', () {
    final board = build((rows) {
      final cards = rows['communication_cards']!;
      cards.firstWhere((c) => c['label'] == 'makan')['color_role'] = 'ungu';
      cards.add({...cards.last, 'id': 'x', 'card_type': 'video', 'label': 'x'});
      cards.add({
        ...cards.firstWhere((c) => c['label'] == 'minum'),
        'id': 'word:tanpa kategori',
        'label': 'tanpa kategori',
        'sort_order': 99,
      });
      rows['card_category_links']!
        ..add({'card_id': 'hilang', 'category_id': kebutuhan, 'sort_order': 0})
        ..add({'card_id': 'word:lapar', 'category_id': 'cat:hilang', 'sort_order': 0});
    });

    expect(card(board, 'makan').role, CardRole.benda);
    expect(board.wordsIn(kebutuhan), hasLength(14));
    expect(board.wordsIn(null), hasLength(31));
    expect(board.starterFor(card(board, 'tanpa kategori'), null),
        StarterKey.none);
    expect(board.isComplete, isTrue);
  });

  test('isComplete dan isEmpty', () {
    expect(build().isComplete, isTrue);
    expect(build().isEmpty, isFalse);

    final tanpaPembuka = build((rows) => rows['starter_sequences']!.clear());
    expect(tanpaPembuka.isComplete, isFalse);
    expect(tanpaPembuka.isEmpty, isFalse);

    // Susunan "merasa" merujuk ke kartu yang tidak ada.
    final pembukaPutus = build((rows) => rows['communication_cards']!
        .removeWhere((c) => c['label'] == 'merasa'));
    expect(pembukaPutus.isComplete, isFalse);

    final tanpaKategori = build((rows) => rows['card_categories']!.clear());
    expect(tanpaKategori.isComplete, isFalse);

    final tanpaTautan = build((rows) => rows['card_category_links']!.clear());
    expect(tanpaTautan.isComplete, isFalse);

    final kosong = build((rows) {
      for (final table in rows.values) {
        table.clear();
      }
    });
    expect(kosong.isEmpty, isTrue);
    expect(kosong.isComplete, isFalse);
  });
}
