import 'dart:math';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../constants/card_role_colors.dart';
import '../models/simbol_model.dart';
import '../services/board_speaker.dart';
import '../services/riwayat_service.dart';
import '../services/simbolku_service.dart';
import '../utils/sentence_composer.dart';
import '../widgets/category_chip.dart';
import '../widgets/fit_label.dart';
import '../widgets/riwayat_save_feedback.dart';
import '../widgets/sentence_strip.dart';
import '../widgets/simbol_card.dart';
import '../widgets/teman_logo.dart';

/// Papan bicara (`docs/PAPAN_BICARA_PLAN.md`). Halaman ini hanya menampilkan
/// dan meneruskan ketukan; aturan kalimat ada di [SentenceComposer].
class SimbolkuPage extends StatefulWidget {
  const SimbolkuPage({super.key});

  @override
  State<SimbolkuPage> createState() => _SimbolkuPageState();
}

class _SimbolkuPageState extends State<SimbolkuPage> {
  static const double _margin = 12;
  static const double _gap = 8;

  final _service = SimbolkuService();
  final _speaker = BoardSpeaker();
  final _scroll = ScrollController();

  /// Bagian yang bisa digulir di atas tab: pita dan ungkapan cepat.
  final _aboveTabsKey = GlobalKey();

  /// Null selama belum ada papan yang bisa ditampilkan.
  SentenceComposer? _composer;

  /// Naik setiap isi strip berubah, supaya ketukan kartu hanya membangun ulang
  /// strip dan tidak seluruh grid.
  final _stripChanges = ValueNotifier(0);

  /// Null selama permintaan ke server belum selesai.
  BoardRefreshStatus? _status;
  bool _fromCache = false;
  bool _isSaving = false;
  bool _warnedNoIndonesian = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _speaker.stop();
    _scroll.dispose();
    _stripChanges.dispose();
    super.dispose();
  }

  /// Papan dari cache tampil lebih dulu; server memperbarui di belakang layar.
  Future<void> _load() async {
    final cached = await _service.readCache();
    if (!mounted) return;
    if (cached != null) {
      setState(() {
        _fromCache = true;
        _showBoard(cached);
      });
    }

    final result = await _service.refresh();
    if (!mounted) return;
    setState(() {
      _status = result.status;
      final board = result.board;
      if (board == null) return;
      final composer = _composer;
      // Papan baru tidak dipasang selagi anak menyusun kalimat. Papan itu
      // sudah ada di cache dan dipakai saat SimbolKu dibuka lagi.
      if (composer == null ||
          result.status == BoardRefreshStatus.updated && composer.isPristine) {
        _fromCache = false;
        _showBoard(board);
      }
    });
  }

  void _showBoard(Board board) {
    final tab = _composer?.categoryId;
    _composer = SentenceComposer(board)
      ..selectTab(board.categories.any((c) => c.id == tab) ? tab : null);
  }

  void _retry() {
    setState(() => _status = null);
    _load();
  }

  void _selectTab(String? categoryId) {
    setState(() => _composer!.selectTab(categoryId));
    // Kembali ke baris kartu pertama tanpa menggeser tab yang menempel.
    final aboveTabs = _aboveTabsKey.currentContext?.size?.height ?? 0;
    _scroll.jumpTo(min(_scroll.offset, aboveTabs));
  }

  void _editStrip(VoidCallback edit) {
    edit();
    _stripChanges.value++;
  }

  void _onCardTapped(BoardCard card) {
    _editStrip(() => _composer!.add(card));
    // Ungkapan cepat langsung diucapkan (K2).
    if (card.type == CardType.phrase) _ucapkan();
  }

  Future<void> _ucapkan() async {
    final composer = _composer!;
    if (!composer.canSpeak) return _message('Pilih kartu dulu.');
    final outcome = await _speaker.speak(composer.sentence);
    if (!mounted) return;
    switch (outcome) {
      case SpeakOutcome.started || SpeakOutcome.superseded:
        break;
      case SpeakOutcome.startedWithoutIndonesian:
        if (_warnedNoIndonesian) return;
        _warnedNoIndonesian = true;
        _message('Suara Bahasa Indonesia belum terpasang, jadi '
            'pengucapannya bisa berbeda.');
      case SpeakOutcome.failed:
        _message('Suara tidak keluar. Periksa volume dan pengaturan '
            'Text-to-speech di HP, lalu coba lagi.');
      case SpeakOutcome.noResponse:
        _message('Mesin suara HP tidak menjawab. Pastikan aplikasi '
            'Text-to-speech terpasang dan aktif, lalu coba lagi.');
    }
  }

  Future<void> _simpanKeHistori() async {
    final composer = _composer!;
    if (!composer.canSpeak) return _message('Pilih kartu dulu.');
    setState(() => _isSaving = true);
    final result = await RiwayatService().saveEvent(
      kind: RiwayatKind.simbolKu,
      text: composer.sentence,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    showRiwayatSaveResult(context, result);
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
      ));
  }

  /// Pesan di atas papan, atau null bila papannya yang terbaru.
  String? get _notice => switch (_status) {
        BoardRefreshStatus.failed =>
          'Tidak tersambung. Memakai kartu yang tersimpan di HP.',
        BoardRefreshStatus.empty || BoardRefreshStatus.incomplete
            when _fromCache =>
          'Kartu terbaru belum tersedia. Memakai kartu yang tersimpan di HP.',
        BoardRefreshStatus.incomplete => 'Sebagian kartu belum tersedia. '
            'Kalimat bisa tampil tanpa pembuka.',
        _ => null,
      };

  // --- TAMPILAN ---

  @override
  Widget build(BuildContext context) {
    final composer = _composer;
    return Theme(
      data: temanTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(),
        body: SafeArea(
          child: composer == null ? _buildStatus() : _buildBoard(composer),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: Center(
        child: IconButton.filled(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Kembali',
        ),
      ),
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TemanLogo(size: 40),
          SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'SimbolKu',
                style: TextStyle(
                  fontFamily: appFontFamily,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Belum ada papan: memuat, gagal, atau kosong.
  Widget _buildStatus() {
    final colors = CardRoleColors.of(context);
    final style = TextStyle(color: colors.label, fontSize: 16);
    final status = _status;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const TemanLogo(size: 120),
            const SizedBox(height: 16),
            if (status == null) ...[
              CircularProgressIndicator(color: colors.action),
              const SizedBox(height: 16),
              Text('Memuat kartu…', style: style),
            ] else ...[
              Text(
                status == BoardRefreshStatus.empty
                    ? 'Belum ada kartu.'
                    : 'Kartu belum bisa dimuat. Periksa koneksi internet.',
                textAlign: TextAlign.center,
                style: style,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _retry,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.action,
                  foregroundColor: colors.onAction,
                  minimumSize: const Size(120, 48),
                ),
                child: const Text('Coba lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(SentenceComposer composer) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(_margin, 4, _margin, _gap),
          child: ListenableBuilder(
            listenable: _stripChanges,
            builder: (context, _) => SentenceStrip(
              composer: composer,
              imageUrl: _service.imageUrl,
              onRemoveStarter: () => _editStrip(composer.removeStarter),
              onRemoveLast: () => _editStrip(composer.removeLast),
              onClear: () => _editStrip(composer.clear),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _margin),
          child: _buildActions(),
        ),
        const SizedBox(height: _gap),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _buildCards(composer, constraints.biggest),
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    final colors = CardRoleColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    );
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: FilledButton(
            onPressed: _ucapkan,
            style: FilledButton.styleFrom(
              backgroundColor: colors.action,
              foregroundColor: colors.onAction,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: shape,
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Icon(Icons.volume_up_rounded),
                  SizedBox(width: 8),
                  Text(
                    'Ucapkan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: _gap),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: _isSaving ? null : _simpanKeHistori,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: colors.label,
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: shape,
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Simpan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCards(SentenceComposer composer, Size area) {
    final cardWidth = (area.width - 2 * _margin - 2 * _gap) / 3;
    const fontSize = 16.0;
    final labelHeight = FitLabel.heightFor(context, fontSize, 2);
    // Gambar sebesar mungkin, tetapi di layar pendek atau huruf besar mengecil
    // supaya baris pertama tetap terlihat utuh.
    final pictureSize =
        min(cardWidth * 0.6, max(32.0, area.height * 0.21 - labelHeight / 2));
    final words = composer.board.wordsIn(composer.categoryId);
    final notice = _notice;
    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            key: _aboveTabsKey,
            children: [
              if (notice != null) _buildNotice(notice),
              _buildPhrases(composer.board.phrases, cardWidth),
            ],
          ),
        ),
        PinnedHeaderSliver(child: _buildTabs(composer)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(_margin, 0, _margin, _margin),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: _gap,
              mainAxisSpacing: _gap,
              mainAxisExtent: SimbolCard.heightFor(
                pictureSize: pictureSize,
                labelHeight: labelHeight,
              ),
            ),
            itemCount: words.length,
            itemBuilder: (context, index) => SimbolCard(
              card: words[index],
              imageUrl: _service.imageUrl(words[index]),
              onTap: () => _onCardTapped(words[index]),
              pictureSize: pictureSize,
              fontSize: fontSize,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotice(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(_margin, 0, _margin, _gap),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFB7791F)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: CardRoleColors.of(context).label,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Tiga ungkapan terlihat sekaligus; selebihnya digulir ke samping.
  Widget _buildPhrases(List<BoardCard> phrases, double cardWidth) {
    if (phrases.isEmpty) return const SizedBox();
    const pictureSize = 26.0;
    const fontSize = 14.0;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Builder(
        builder: (context) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: _margin),
          child: Row(
            spacing: _gap,
            children: [
              for (final phrase in phrases)
                SizedBox(
                  width: cardWidth,
                  height: SimbolCard.heightFor(
                    pictureSize: pictureSize,
                    labelHeight: FitLabel.heightFor(context, fontSize, 2),
                  ),
                  child: SimbolCard(
                    card: phrase,
                    imageUrl: _service.imageUrl(phrase),
                    onTap: () => _onCardTapped(phrase),
                    pictureSize: pictureSize,
                    fontSize: fontSize,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tab menempel di atas saat kartu digulir. Di layar kecil atau huruf besar
  /// menjadi dua baris, sehingga semuanya selalu terlihat.
  Widget _buildTabs(SentenceComposer composer) {
    return Container(
      color: AppColors.background,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: _margin, vertical: _gap),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (id, name) in [
              (null, 'Semua'),
              for (final tab in composer.board.categories) (tab.id, tab.name),
            ])
              ConstrainedBox(
                constraints: BoxConstraints(
                  // Paling sedikit dua tab per baris.
                  maxWidth: (constraints.maxWidth - 6) / 2,
                ),
                child: CategoryChip(
                  label: name,
                  isSelected: composer.categoryId == id,
                  onTap: () => _selectTab(id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
