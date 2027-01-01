/// Menyusun potongan hasil pengenal suara menjadi satu teks.
///
/// Pengenal suara mengirim ulang ucapan yang sama berkali-kali sambil
/// membetulkannya, lalu mulai lagi dari kosong untuk ucapan berikutnya. Kelas
/// ini menjaga supaya ucapan yang sudah selesai tidak ikut tertimpa.
class CaptionTranscript {
  /// Diam selama ini dianggap pergantian pembicaraan, jadi diberi baris kosong.
  static const longPause = Duration(seconds: 3);

  /// Diam selama ini membuat kata pertama yang berbeda dianggap ucapan baru,
  /// bukan pembetulan.
  static const _shortPause = Duration(milliseconds: 1500);

  /// Ucapan yang sudah selesai, lengkap dengan jaraknya.
  String _closed = '';

  /// Ucapan yang masih bisa dibetulkan, dan jarak di depannya.
  String _open = '';
  String _gap = '';

  /// Kata yang sudah selesai di sesi pengenal suara yang sedang berjalan.
  List<String> _sessionWords = [];
  String _lastClosed = '';
  DateTime? _heardAt;

  String get text => _open.isEmpty ? _closed : '$_closed$_gap$_open';

  bool get isEmpty => text.isEmpty;

  void clear() {
    _closed = _open = _gap = _lastClosed = '';
    _sessionWords = [];
    _heardAt = null;
  }

  /// Hasil terbaru dari pengenal suara. [isFinal] berarti sesinya selesai.
  void hear(String spoken, {required DateTime now, bool isFinal = false}) {
    var words = _split(spoken);
    // Sebagian mesin mengirim seluruh sesi, termasuk yang sudah selesai.
    if (_repeatsSession(words)) words = words.sublist(_sessionWords.length);
    if (words.isEmpty) return;

    final silence = now.difference(_heardAt ?? now);
    // Hasil akhir sering mengulang ucapan yang baru saja ditutup.
    if (isFinal &&
        _open.isEmpty &&
        silence < _shortPause &&
        _sameWords(words, _split(_lastClosed))) {
      return;
    }

    if (_open.isNotEmpty) {
      final open = _split(_open);
      if (silence >= longPause && _continues(words, open)) {
        // Mesin menyambung ucapan lama; jedanya tetap ditandai.
        closePhrase();
        words = words.sublist(open.length);
      } else if (!isFinal && _startsOver(words, open, silence)) {
        closePhrase();
      }
    }
    if (_open.isEmpty) {
      _gap = _closed.isEmpty ? '' : (silence >= longPause ? '\n\n' : ' ');
    }
    final phrase = words.join(' ');
    if (phrase != _open) _heardAt = now;
    _open = phrase;
  }

  /// Ucapan yang terbuka tidak akan dibetulkan lagi.
  void closePhrase() {
    if (_open.isEmpty) return;
    _closed = text;
    _sessionWords = [..._sessionWords, ..._split(_open)];
    _lastClosed = _open;
    _open = '';
  }

  /// Pengenal suara akan dinyalakan lagi dan mulai dari kosong.
  void endSession() {
    closePhrase();
    _sessionWords = [];
  }

  bool _repeatsSession(List<String> words) =>
      _sessionWords.isNotEmpty &&
      words.length > _sessionWords.length &&
      _matches(words, _sessionWords) >= _sessionWords.length * 0.8;

  static bool _continues(List<String> words, List<String> open) =>
      words.length > open.length && _matches(words, open) == open.length;

  static bool _startsOver(
    List<String> words,
    List<String> open,
    Duration silence,
  ) {
    final quiet = silence >= _shortPause;
    return _matches(words.take(1).toList(), open) == 0
        ? quiet || words.length < open.length
        : quiet && words.length * 2 <= open.length;
  }

  /// Berapa kata di posisi yang sama yang bunyinya sama.
  static int _matches(List<String> a, List<String> b) {
    var same = 0;
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (_plain(a[i]) == _plain(b[i])) same++;
    }
    return same;
  }

  static bool _sameWords(List<String> a, List<String> b) =>
      a.length == b.length && _matches(a, b) == a.length;

  static String _plain(String word) =>
      word.toLowerCase().replaceAll(RegExp(r'[.,!?]'), '');

  static List<String> _split(String text) =>
      [for (final word in text.split(RegExp(r'\s+'))) if (word.isNotEmpty) word];
}
