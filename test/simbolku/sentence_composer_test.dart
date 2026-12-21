import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/models/simbol_model.dart';
import 'package:inkusense/utils/sentence_composer.dart';

import '../support/seed_board.dart';

/// Kalimat bila satu kartu dipilih di strip kosong. Ditulis lengkap, bukan
/// dihitung, supaya test ini tidak mengulang logika yang diuji.
const _sentences = <String?, Map<String, String>>{
  kebutuhan: {
    'lapar': 'saya merasa lapar',
    'makan': 'saya mau makan',
    'minum': 'saya mau minum',
    'pipis': 'saya mau pipis',
    'BAB': 'saya mau buang air besar',
    'cuci tangan': 'saya mau cuci tangan',
    'mandi': 'saya mau mandi',
    'sikat gigi': 'saya mau sikat gigi',
    'ganti baju': 'saya mau ganti baju',
    'istirahat': 'saya mau istirahat',
    'sakit': 'saya merasa sakit',
    'tolong': 'tolong',
    'toilet': 'saya mau ke toilet',
    'selesai': 'selesai',
  },
  kegiatan: {
    'bangun': 'saya mau bangun',
    'mandi': 'saya mau mandi',
    'sikat gigi': 'saya mau sikat gigi',
    'berpakaian': 'saya mau berpakaian',
    'sarapan': 'saya mau sarapan',
    'ke sekolah': 'saya mau ke sekolah',
    'belajar': 'saya mau belajar',
    'bermain': 'saya mau bermain',
    'makan': 'saya mau makan',
    'istirahat': 'saya mau istirahat',
    'pulang': 'saya mau pulang',
    'tidur': 'saya mau tidur',
    'selesai': 'selesai',
  },
  perasaan: {
    'senang': 'saya merasa senang',
    'sedih': 'saya merasa sedih',
    'marah': 'saya merasa marah',
    'takut': 'saya merasa takut',
    'bingung': 'saya merasa bingung',
    'capek': 'saya merasa capek',
    'bosan': 'saya merasa bosan',
    'sakit': 'saya merasa sakit',
    'tenang': 'saya merasa tenang',
  },
  null: {
    'makan': 'saya mau makan',
    'minum': 'saya mau minum',
    'toilet': 'saya mau ke toilet',
    'mandi': 'saya mau mandi',
    'bermain': 'saya mau bermain',
    'tidur': 'saya mau tidur',
    'senang': 'saya merasa senang',
    'sedih': 'saya merasa sedih',
    'tolong': 'tolong',
    'lapar': 'saya merasa lapar',
    'pipis': 'saya mau pipis',
    'BAB': 'saya mau buang air besar',
    'cuci tangan': 'saya mau cuci tangan',
    'sikat gigi': 'saya mau sikat gigi',
    'ganti baju': 'saya mau ganti baju',
    'istirahat': 'saya mau istirahat',
    'sakit': 'saya merasa sakit',
    'bangun': 'saya mau bangun',
    'berpakaian': 'saya mau berpakaian',
    'sarapan': 'saya mau sarapan',
    'ke sekolah': 'saya mau ke sekolah',
    'belajar': 'saya mau belajar',
    'pulang': 'saya mau pulang',
    'marah': 'saya merasa marah',
    'takut': 'saya merasa takut',
    'bingung': 'saya merasa bingung',
    'capek': 'saya merasa capek',
    'bosan': 'saya merasa bosan',
    'tenang': 'saya merasa tenang',
    'selesai': 'selesai',
  },
};

void main() {
  final rows = seedRows();
  final board = Board.fromRows(
    categories: rows['card_categories']!,
    cards: rows['communication_cards']!,
    links: rows['card_category_links']!,
    starters: rows['starter_sequences']!,
  );
  BoardCard word(String label) =>
      board.wordsIn(null).firstWhere((c) => c.label == label);
  BoardCard phrase(String label) =>
      board.phrases.firstWhere((c) => c.label == label);

  late SentenceComposer strip;
  setUp(() => strip = SentenceComposer(board));

  void addAll(List<String> labels) => labels.map(word).forEach(strip.add);
  String opener() => strip.starter.map((c) => c.label).join(' ');

  for (final MapEntry(key: tab, value: sentences) in _sentences.entries) {
    test('kalimat untuk setiap kartu di tab ${tab ?? 'Semua'}', () {
      final actual = {
        for (final card in board.wordsIn(tab))
          card.label: (SentenceComposer(board)
                ..selectTab(tab)
                ..add(card))
              .sentence,
      };
      expect(actual, sentences);
    });
  }

  test('strip kosong menampilkan pembuka bawaan tab, tapi belum bisa diucapkan',
      () {
    expect(opener(), 'saya mau');
    strip.selectTab(perasaan);
    expect(opener(), 'saya merasa');
    strip.selectTab(kegiatan);
    expect(opener(), 'saya mau');

    expect(strip.canSpeak, isFalse);
    expect(strip.sentence, isEmpty);
    expect(strip.isPristine, isTrue);
  });

  test('pembuka ditentukan kartu pertama dan tidak berubah sesudahnya', () {
    addAll(['makan', 'senang']);
    expect(strip.sentence, 'saya mau makan senang');

    strip
      ..clear()
      ..selectTab(perasaan)
      ..add(word('senang'))
      ..selectTab(kebutuhan);
    expect(opener(), 'saya merasa');
    strip.add(word('makan'));
    expect(strip.sentence, 'saya merasa senang makan');

    strip.clear();
    addAll(['tolong', 'makan']);
    expect(strip.sentence, 'tolong makan');
  });

  test('pembuka yang dihapus tidak muncul lagi sampai strip dikosongkan', () {
    strip.removeStarter();
    expect(opener(), isEmpty);
    expect(strip.isPristine, isFalse);
    strip.selectTab(perasaan);
    expect(opener(), isEmpty);
    addAll(['makan', 'minum']);
    expect(strip.sentence, 'makan minum');

    // Masih ada satu kartu: belum dikosongkan.
    strip.removeLast();
    expect(strip.sentence, 'makan');

    // Kartu terakhir dihapus = dikosongkan (K4).
    strip.removeLast();
    expect(opener(), 'saya merasa');
    expect(strip.isPristine, isTrue);

    strip
      ..removeStarter()
      ..clear();
    expect(opener(), 'saya merasa');
  });

  test('pembuka bisa dihapus setelah kartu dipilih', () {
    addAll(['makan']);
    strip.removeStarter();
    expect(strip.sentence, 'makan');
    strip.selectTab(perasaan);
    expect(strip.sentence, 'makan');
  });

  test('hapus terakhir saat hanya ada pembuka menghapus pembuka', () {
    strip.removeLast();
    expect(opener(), isEmpty);
    strip.removeLast();
    expect(opener(), isEmpty);
    addAll(['makan']);
    expect(strip.sentence, 'makan');
  });

  test('menghapus pembuka yang tidak ada tidak berpengaruh', () {
    addAll(['tolong']);
    strip.removeStarter();
    expect(strip.sentence, 'tolong');
    strip.removeLast();
    expect(opener(), 'saya mau');
  });

  test('kartu pembuka yang dipilih sendiri tidak membuat pembuka dobel', () {
    final [saya, mau] = board.starterCards(StarterKey.mau);
    for (final tab in [null, kebutuhan, perasaan]) {
      strip
        ..clear()
        ..selectTab(tab)
        ..add(mau);
      addAll(['makan']);
      expect(strip.sentence, 'mau makan', reason: '$tab');
    }

    strip
      ..clear()
      ..add(saya)
      ..add(mau);
    addAll(['makan']);
    expect(strip.sentence, 'saya mau makan');
  });

  test('ungkapan cepat utuh, tanpa pembuka, di setiap tab', () {
    for (final tab in [null, kebutuhan, kegiatan, perasaan]) {
      for (final text in [
        'Saya ingin ditemani',
        'Saya butuh istirahat',
        'Tolong bantu saya',
      ]) {
        strip
          ..clear()
          ..selectTab(tab)
          ..add(phrase(text));
        expect(strip.sentence, text);
        expect(strip.starter, isEmpty);
      }
    }
  });

  test('ungkapan mengganti isi strip; kata sesudahnya memulai kalimat baru',
      () {
    addAll(['makan']);
    strip.add(phrase('Tolong bantu saya'));
    expect(strip.sentence, 'Tolong bantu saya');
    addAll(['minum']);
    expect(strip.sentence, 'saya mau minum');

    // Ungkapan bukan "dikosongkan" (K4), jadi pembuka yang dihapus tetap hilang.
    strip
      ..removeStarter()
      ..add(phrase('Tolong bantu saya'));
    addAll(['minum']);
    expect(strip.sentence, 'minum');
  });

  test('kartu yang sama boleh diulang', () {
    addAll(['makan', 'makan']);
    expect(strip.sentence, 'saya mau makan makan');
  });
}
