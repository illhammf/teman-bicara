import '../models/simbol_model.dart';

/// Label kartu yang gambarnya ada di `assets/images/kartu/`. Gambarnya dibuat
/// di `tool/gambar/`.
const Set<String> _withPicture = {
  'saya',
  'mau',
  'merasa',
  'makan',
  'minum',
  'toilet',
  'mandi',
  'bermain',
  'tidur',
  'lapar',
  'pipis',
  'bab',
  'cuci tangan',
  'sikat gigi',
  'ganti baju',
  'istirahat',
  'sakit',
  'bangun',
  'berpakaian',
  'sarapan',
  'ke sekolah',
  'belajar',
  'pulang',
  'senang',
  'sedih',
  'marah',
  'takut',
  'bingung',
  'capek',
  'bosan',
  'tenang',
  'tolong',
  'selesai',
  'saya ingin ditemani',
  'saya butuh istirahat',
  'tolong bantu saya',
};

/// Gambar bawaan aplikasi untuk [card], atau null bila belum dibuat.
String? cardImageAsset(BoardCard card) {
  final label = card.label.toLowerCase();
  if (!_withPicture.contains(label)) return null;
  return 'assets/images/kartu/${label.replaceAll(' ', '_')}.png';
}
