import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/models/simbol_model.dart';
import 'package:inkusense/services/backend_status.dart';
import 'package:inkusense/services/simbolku_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_auth.dart';
import '../support/fake_backend.dart';
import '../support/seed_board.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeBackend server;
  final service = SimbolkuService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = FakeBackend()..boardRows = seedRows();
    await startSupabase(server);
    await signInRegistered();
  });
  tearDown(stopSupabase);

  List<String> words(Board? board) =>
      [for (final card in board!.wordsIn(null)) card.label];

  Future<String?> rawCache() async =>
      (await SharedPreferences.getInstance())
          .getString(SimbolkuService.cacheKey);

  test('papan dari server disimpan dan bisa dibaca lagi dari cache', () async {
    expect(await service.readCache(), isNull);

    final result = await service.refresh();
    expect(result.status, BoardRefreshStatus.updated);
    expect(words(result.board), hasLength(30));

    final cached = await service.readCache();
    expect(words(cached), words(result.board));
    expect(cached!.phrases, hasLength(3));
    expect(cached.starterCards(StarterKey.merasa).map((c) => c.label),
        ['saya', 'merasa']);
    expect(cached.wordsIn(kebutuhan).map((c) => c.label),
        result.board!.wordsIn(kebutuhan).map((c) => c.label));
  });

  test('hanya kartu global yang aktif, walau server boleh mengirim lainnya',
      () async {
    final cards = server.boardRows['communication_cards']!;
    cards.add({
      ...cards.last,
      'id': 'pribadi',
      'card_type': 'word',
      'label': 'kartu anak',
      'owner_child_id': 'c1',
    });
    cards.firstWhere((c) => c['label'] == 'makan')['is_active'] = false;
    server.boardRows['card_categories']!.last['is_active'] = false;

    final board = (await service.refresh()).board!;
    expect(words(board), isNot(contains('kartu anak')));
    expect(words(board), isNot(contains('makan')));
    expect(words(board), hasLength(29));
    expect(board.categories.map((c) => c.slug), ['kebutuhan', 'kegiatan']);
    // Tautan ke kartu nonaktif masih ada di server, dan diabaikan.
    expect(board.wordsIn(kebutuhan), hasLength(13));
  });

  test('papan hanya dibaca: empat GET, tidak ada tulis', () async {
    server.requests.clear();
    await service.refresh();
    expect(server.requests.map((r) => r.method).toSet(), {'GET'});
    expect(
      server.requests.map((r) => r.path.split('/').last).toSet(),
      FakeBackend.boardTables,
    );
    expect(server.requests, hasLength(4));
  });

  group('cache baik tidak ditimpa saat', () {
    late String good;
    setUp(() async {
      await service.refresh();
      good = (await rawCache())!;
    });

    Future<void> expectKept(BoardRefreshStatus status) async {
      expect((await service.refresh()).status, status);
      expect(await rawCache(), good);
      expect(words(await service.readCache()), hasLength(30));
    }

    test('koneksi putus', () async {
      server.boardOffline = true;
      await expectKept(BoardRefreshStatus.failed);
    });

    for (final table in FakeBackend.boardTables) {
      test('tabel $table ditolak', () async {
        server.boardErrorTable = table;
        await expectKept(BoardRefreshStatus.failed);
      });
    }

    test('hasil kosong', () async {
      server.boardRows = {};
      await expectKept(BoardRefreshStatus.empty);
    });

    for (final table in [
      'card_categories',
      'card_category_links',
      'starter_sequences',
    ]) {
      test('hanya $table yang kosong', () async {
        server.boardRows[table] = [];
        await expectKept(BoardRefreshStatus.incomplete);
      });
    }

    test('bentuk data tidak dikenal', () async {
      server.boardRows['card_categories']!.first['slug'] = null;
      await expectKept(BoardRefreshStatus.failed);
    });

    test('backend tidak tersedia', () async {
      BackendStatus.isSupabaseAvailable = false;
      await expectKept(BoardRefreshStatus.failed);
    });
  });

  test('papan yang belum lengkap tetap dikembalikan', () async {
    server.boardRows['starter_sequences'] = [];
    final result = await service.refresh();
    expect(result.status, BoardRefreshStatus.incomplete);
    expect(words(result.board), hasLength(30));
    expect(await rawCache(), isNull);
  });

  test('cache rusak atau tidak lengkap dianggap tidak ada', () async {
    final prefs = await SharedPreferences.getInstance();
    for (final bad in [
      'bukan json',
      '[]',
      '{}',
      jsonEncode({
        'categories': <Object>[],
        'cards': <Object>[],
        'links': <Object>[],
        'starters': <Object>[],
      }),
    ]) {
      await prefs.setString(SimbolkuService.cacheKey, bad);
      expect(await service.readCache(), isNull, reason: bad);
    }
  });

  test('cache lama simbolku_cache_data diabaikan dan tidak dihapus', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('simbolku_cache_data', '[{"title":"Makan"}]');
    expect(await service.readCache(), isNull);
    await service.refresh();
    expect(prefs.getString('simbolku_cache_data'), '[{"title":"Makan"}]');
  });

  test('gambar kartu dari bucket content', () {
    BoardCard card(String? path) => BoardCard(
          id: 'x',
          type: CardType.word,
          label: 'x',
          role: CardRole.benda,
          imagePath: path,
        );
    expect(service.imageUrl(card(null)), isNull);
    expect(service.imageUrl(card('')), isNull);
    expect(
      service.imageUrl(card('cards/makan.png')),
      endsWith('/storage/v1/object/public/content/cards/makan.png'),
    );
    BackendStatus.isSupabaseAvailable = false;
    expect(service.imageUrl(card('cards/makan.png')), isNull);
  });
}
