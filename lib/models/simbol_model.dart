/// Jenis kartu (`communication_cards.card_type`).
enum CardType { word, phrase, starter }

/// Peran kata (`color_role`). Kode warnanya ada di tema (`CardRoleColors`).
enum CardRole { orang, aksi, perasaan, sosial, benda }

/// Pembuka kalimat: "saya mau", "saya merasa", atau tanpa pembuka.
enum StarterKey { mau, merasa, none }

/// Satu kartu global dari `communication_cards`.
class BoardCard {
  final String id;
  final CardType type;
  final String label;
  final String? spokenText;

  /// Pembuka khusus kartu ini; null = ikut kategori.
  final StarterKey? starterOverride;
  final CardRole role;
  final String? imagePath;
  final String? iconName;
  final int sortOrder;

  const BoardCard({
    required this.id,
    required this.type,
    required this.label,
    required this.role,
    this.spokenText,
    this.starterOverride,
    this.imagePath,
    this.iconName,
    this.sortOrder = 0,
  });

  /// Yang diucapkan dan disimpan untuk kartu ini.
  String get speech => spokenText ?? label;

  /// Null bila jenis kartunya tidak dikenal aplikasi versi ini.
  static BoardCard? fromRow(Map<String, dynamic> row) {
    final type = CardType.values.asNameMap()[row['card_type']];
    final id = row['id'];
    final label = row['label'];
    if (type == null || id is! String || label is! String) return null;
    return BoardCard(
      id: id,
      type: type,
      label: label,
      spokenText: row['spoken_text'] as String?,
      starterOverride: StarterKey.values.asNameMap()[row['starter_override']],
      role: CardRole.values.asNameMap()[row['color_role']] ?? CardRole.benda,
      imagePath: row['image_path'] as String?,
      iconName: row['icon_name'] as String?,
      sortOrder: _order(row),
    );
  }
}

/// Satu tab dari `card_categories`. Tab "Semua" bukan kategori.
class BoardCategory {
  final String id;
  final String slug;
  final String name;
  final StarterKey defaultStarter;
  final int sortOrder;

  const BoardCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.defaultStarter,
    required this.sortOrder,
  });
}

int _order(Map<String, dynamic> row) =>
    (row['sort_order'] as num?)?.toInt() ?? 0;

/// Seluruh isi papan bicara (`DATABASE_DESIGN.md` bagian 14).
///
/// Baris yang merujuk ke kartu atau kategori yang tidak ada diabaikan, supaya
/// satu baris cacat tidak menggagalkan papan.
class Board {
  /// Pembuka strip kosong di tab "Semua" (keputusan 15).
  static const StarterKey allTabStarter = StarterKey.mau;

  final List<BoardCategory> categories;
  final List<BoardCard> phrases;

  /// Semua kata aktif tanpa duplikat, menurut `communication_cards.sort_order`.
  final List<BoardCard> _words;
  final Map<String, List<BoardCard>> _wordsByCategory;
  final Map<StarterKey, List<BoardCard>> _starters;
  final Set<StarterKey> _brokenStarters;

  const Board._(
    this.categories,
    this.phrases,
    this._words,
    this._wordsByCategory,
    this._starters,
    this._brokenStarters,
  );

  factory Board.fromRows({
    required List<dynamic> categories,
    required List<dynamic> cards,
    required List<dynamic> links,
    required List<dynamic> starters,
  }) {
    final cardsById = <String, BoardCard>{};
    for (final row in cards.cast<Map<String, dynamic>>()) {
      final card = BoardCard.fromRow(row);
      if (card != null) cardsById[card.id] = card;
    }
    int byOrder(BoardCard a, BoardCard b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      return order != 0 ? order : a.label.compareTo(b.label);
    }

    List<BoardCard> ofType(CardType type) =>
        cardsById.values.where((c) => c.type == type).toList()..sort(byOrder);

    final tabs = [
      for (final row in categories.cast<Map<String, dynamic>>())
        BoardCategory(
          id: row['id'] as String,
          slug: row['slug'] as String,
          name: row['name'] as String,
          defaultStarter:
              StarterKey.values.asNameMap()[row['default_starter']] ??
                  StarterKey.none,
          sortOrder: _order(row),
        ),
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final linked = {
      for (final tab in tabs) tab.id: <({int order, BoardCard card})>[],
    };
    for (final row in links.cast<Map<String, dynamic>>()) {
      final card = cardsById[row['card_id']];
      if (card?.type != CardType.word) continue;
      linked[row['category_id']]?.add((order: _order(row), card: card!));
    }

    final sequences = <StarterKey, List<BoardCard>>{};
    final broken = <StarterKey>{};
    final starterRows = starters.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => (a['position'] as num).compareTo(b['position'] as num));
    for (final row in starterRows) {
      final key = StarterKey.values.asNameMap()[row['starter_key']];
      if (key == null) continue;
      final card = cardsById[row['card_id']];
      if (card == null) {
        broken.add(key);
      } else {
        (sequences[key] ??= []).add(card);
      }
    }

    return Board._(
      tabs,
      ofType(CardType.phrase),
      ofType(CardType.word),
      linked.map((id, items) {
        items.sort((a, b) {
          final order = a.order.compareTo(b.order);
          return order != 0 ? order : a.card.label.compareTo(b.card.label);
        });
        return MapEntry(id, [for (final item in items) item.card]);
      }),
      sequences,
      broken,
    );
  }

  /// Kartu kata di tab [categoryId]; null = tab "Semua".
  List<BoardCard> wordsIn(String? categoryId) =>
      categoryId == null ? _words : _wordsByCategory[categoryId] ?? const [];

  List<BoardCard> starterCards(StarterKey key) => _starters[key] ?? const [];

  /// Pembuka efektif [card] bila dipilih pertama di tab [categoryId]
  /// (`DATABASE_DESIGN.md` 14.4).
  StarterKey starterFor(BoardCard card, String? categoryId) {
    if (card.starterOverride != null) return card.starterOverride!;
    for (final tab in categories) {
      final matches = categoryId == null
          ? wordsIn(tab.id).any((c) => c.id == card.id)
          : tab.id == categoryId;
      if (matches) return tab.defaultStarter;
    }
    return StarterKey.none;
  }

  bool get isEmpty => _words.isEmpty;

  /// Layak menggantikan cache: ada kata di kategori, dan setiap pembuka yang
  /// dipakai punya susunan utuh.
  bool get isComplete {
    if (!_wordsByCategory.values.any((words) => words.isNotEmpty)) return false;
    final used = {
      allTabStarter,
      for (final tab in categories) tab.defaultStarter,
      ..._words.map((word) => word.starterOverride).nonNulls,
    }..remove(StarterKey.none);
    return used.every(
      (key) => starterCards(key).isNotEmpty && !_brokenStarters.contains(key),
    );
  }
}
