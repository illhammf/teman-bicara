import 'dart:io';

/// Isi `supabase/seed.sql` dalam bentuk baris PostgREST, supaya test papan
/// selalu memakai seed yang sebenarnya. File seed hanya dibaca.
///
/// `id` dibuat dari jenis dan label ('word:makan', 'cat:kebutuhan').
Map<String, List<Map<String, dynamic>>> seedRows() {
  final sql = File('supabase/seed.sql').readAsStringSync();

  String? text(String raw) =>
      raw == 'null' ? null : raw.substring(1, raw.length - 1);

  const value = r"(null|'[^']*')";

  final categories = [
    for (final m in RegExp(
      r"^\s+\('(\w+)',\s+'([^']+)',\s+'(\w+)',\s+(\d+), true\)",
      multiLine: true,
    ).allMatches(sql))
      <String, dynamic>{
        'id': 'cat:${m[1]}',
        'slug': m[1],
        'name': m[2],
        'default_starter': m[3],
        'sort_order': int.parse(m[4]!),
      },
  ];

  final cards = [
    for (final m in RegExp(
      "\\(null, '(\\w+)',\\s+'([^']+)',\\s+$value,\\s+$value,\\s+'(\\w+)',"
      '\\s+$value,\\s+(\\d+), true\\)',
    ).allMatches(sql))
      <String, dynamic>{
        'id': '${m[1]}:${m[2]}',
        'card_type': m[1],
        'label': m[2],
        'spoken_text': text(m[3]!),
        'starter_override': text(m[4]!),
        'color_role': m[5],
        'image_path': null,
        'icon_name': text(m[6]!),
        'sort_order': int.parse(m[7]!),
      },
  ];

  final starters = [
    for (final m in RegExp(r"\('(\w+)',\s+(\d)::smallint, '(\w+)'\)")
        .allMatches(sql))
      <String, dynamic>{
        'starter_key': m[1],
        'position': int.parse(m[2]!),
        'card_id': 'starter:${m[3]}',
      },
  ];

  final links = [
    for (final m in RegExp(
      r"\('(word|phrase)',\s+'([^']+)',\s+'(\w+)',\s+(\d+)\)",
    ).allMatches(sql))
      <String, dynamic>{
        'card_id': '${m[1]}:${m[2]}',
        'category_id': 'cat:${m[3]}',
        'sort_order': int.parse(m[4]!),
      },
  ];

  return {
    'card_categories': categories,
    'communication_cards': cards,
    'card_category_links': links,
    'starter_sequences': starters,
  };
}

const kebutuhan = 'cat:kebutuhan';
const kegiatan = 'cat:kegiatan';
const perasaan = 'cat:perasaan';
