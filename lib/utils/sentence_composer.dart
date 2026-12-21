import '../models/simbol_model.dart';

/// Penyusun kalimat papan bicara (`DATABASE_DESIGN.md` 14.4). Tanpa UI.
///
/// Pembuka ditentukan kartu pertama, tidak dobel, dan bila dihapus pengguna
/// tidak muncul lagi sampai strip dikosongkan.
class SentenceComposer {
  SentenceComposer(this.board);

  final Board board;

  String? _categoryId;
  StarterKey _starterKey = Board.allTabStarter;
  bool _starterRemoved = false;
  final List<BoardCard> _cards = [];

  /// Tab yang aktif; null = "Semua".
  String? get categoryId => _categoryId;

  List<BoardCard> get cards => List.unmodifiable(_cards);

  /// Pembuka yang tampil sekarang.
  List<BoardCard> get starter =>
      _starterRemoved ? const [] : board.starterCards(_starterKey);

  /// Strip yang hanya berisi pembuka belum menjadi kalimat.
  bool get canSpeak => _cards.isNotEmpty;

  /// Belum disentuh pengguna, jadi papan boleh diganti.
  bool get isPristine => _cards.isEmpty && !_starterRemoved;

  /// Satu-satunya sumber teks yang diucapkan dan disimpan.
  String get sentence => canSpeak
      ? [...starter, ..._cards].map((card) => card.speech).join(' ')
      : '';

  void selectTab(String? categoryId) {
    _categoryId = categoryId;
    if (_cards.isEmpty) _starterKey = _tabStarter;
  }

  void add(BoardCard card) {
    // Ungkapan cepat selalu berdiri sendiri.
    if (card.type == CardType.phrase ||
        _cards.any((c) => c.type == CardType.phrase)) {
      _cards.clear();
    }
    if (_cards.isEmpty) {
      _starterKey = card.type == CardType.word
          ? board.starterFor(card, _categoryId)
          : StarterKey.none;
    }
    _cards.add(card);
  }

  void removeLast() {
    if (_cards.isEmpty) return removeStarter();
    _cards.removeLast();
    if (_cards.isEmpty) clear();
  }

  void removeStarter() {
    if (starter.isNotEmpty) _starterRemoved = true;
  }

  void clear() {
    _cards.clear();
    _starterRemoved = false;
    _starterKey = _tabStarter;
  }

  StarterKey get _tabStarter {
    if (_categoryId == null) return Board.allTabStarter;
    for (final tab in board.categories) {
      if (tab.id == _categoryId) return tab.defaultStarter;
    }
    return StarterKey.none;
  }
}
