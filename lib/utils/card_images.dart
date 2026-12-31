import '../models/simbol_model.dart';

/// Label kartu yang gambarnya ada di `assets/images/kartu/`. Gambarnya dibuat
/// di `tool/gambar/`.
const Set<String> _withPicture = {
  'saya',
  'makan',
  'minum',
  'toilet',
  'senang',
  'tolong',
};

/// Gambar bawaan aplikasi untuk [card], atau null bila belum dibuat.
String? cardImageAsset(BoardCard card) {
  final label = card.label.toLowerCase();
  if (!_withPicture.contains(label)) return null;
  return 'assets/images/kartu/${label.replaceAll(' ', '_')}.png';
}
