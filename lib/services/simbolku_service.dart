import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/simbol_model.dart';
import 'backend_status.dart';
import 'supabase_service.dart';

enum BoardRefreshStatus {
  /// Papan lengkap; cache sudah diperbarui.
  updated,

  /// Ada kartu, tetapi kategori, tautan, atau susunan pembuka tidak utuh.
  incomplete,

  /// Server tidak mengirim satu pun kartu kata.
  empty,

  /// Koneksi putus, ditolak server, atau backend tidak tersedia.
  failed,
}

class BoardRefresh {
  final BoardRefreshStatus status;

  /// Null bila [BoardRefreshStatus.empty] atau [BoardRefreshStatus.failed].
  final Board? board;

  const BoardRefresh(this.status, [this.board]);
}

/// Papan bicara SimbolKu: empat tabel konten, hanya dibaca, dan cache seluruh
/// papan di HP. Cache hanya diganti oleh papan yang lengkap.
class SimbolkuService {
  static const String cacheKey = 'papan_bicara_cache_v1';
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Bucket gambar kartu (`communication_cards.image_path`).
  static const String imageBucket = 'content';

  SupabaseClient get _client => SupabaseService().client;

  /// Papan terakhir yang tersimpan di HP; null bila tidak ada atau rusak.
  Future<Board?> readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(cacheKey);
      if (raw == null) return null;
      final board = _parse(jsonDecode(raw) as Map<String, dynamic>);
      return board.isComplete ? board : null;
    } catch (_) {
      return null;
    }
  }

  /// Mengambil papan terbaru. Tidak pernah melempar error.
  Future<BoardRefresh> refresh() async {
    final Map<String, dynamic> rows;
    final Board board;
    try {
      rows = await _fetch();
      board = _parse(rows);
    } catch (_) {
      return const BoardRefresh(BoardRefreshStatus.failed);
    }
    if (board.isEmpty) return const BoardRefresh(BoardRefreshStatus.empty);
    if (!board.isComplete) {
      return BoardRefresh(BoardRefreshStatus.incomplete, board);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        cacheKey,
        jsonEncode({
          'version': 1,
          'saved_at': DateTime.now().toUtc().toIso8601String(),
          ...rows,
        }),
      );
    } catch (_) {
      // Papan tetap bisa dipakai walau tidak tersimpan di HP.
    }
    return BoardRefresh(BoardRefreshStatus.updated, board);
  }

  /// Alamat gambar kartu, atau null bila kartu memakai ikon.
  String? imageUrl(BoardCard card) {
    final path = card.imagePath;
    if (path == null || path.isEmpty || !BackendStatus.isSupabaseAvailable) {
      return null;
    }
    return _client.storage.from(imageBucket).getPublicUrl(path);
  }

  /// RLS juga mengizinkan operator membaca kartu nonaktif dan pendamping
  /// membaca kartu pribadi anaknya, jadi filternya wajib ada di sini.
  Future<Map<String, dynamic>> _fetch() async {
    final client = _client;
    final [categories, cards, links, starters] = await Future.wait([
      client
          .from('card_categories')
          .select('id, slug, name, default_starter, sort_order')
          .eq('is_active', true)
          .retry(enabled: false, requestTimeout: requestTimeout),
      client
          .from('communication_cards')
          .select('id, card_type, label, spoken_text, starter_override, '
              'color_role, image_path, icon_name, sort_order')
          .isFilter('owner_child_id', null)
          .eq('is_active', true)
          .retry(enabled: false, requestTimeout: requestTimeout),
      client
          .from('card_category_links')
          .select('card_id, category_id, sort_order')
          .retry(enabled: false, requestTimeout: requestTimeout),
      client
          .from('starter_sequences')
          .select('starter_key, position, card_id')
          .retry(enabled: false, requestTimeout: requestTimeout),
    ]);
    return {
      'categories': categories,
      'cards': cards,
      'links': links,
      'starters': starters,
    };
  }

  Board _parse(Map<String, dynamic> rows) => Board.fromRows(
        categories: rows['categories'] as List<dynamic>,
        cards: rows['cards'] as List<dynamic>,
        links: rows['links'] as List<dynamic>,
        starters: rows['starters'] as List<dynamic>,
      );
}
