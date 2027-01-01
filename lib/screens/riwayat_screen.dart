import 'package:flutter/material.dart';
import '../models/riwayat_model.dart';
import '../services/riwayat_service.dart';
import 'pilih_anak_screen.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/bouncy.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_message.dart';
import '../widgets/teman_loading.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final RiwayatService _service = RiwayatService();
  RiwayatLoadResult? _result;
  List<RiwayatModel> _allData = [];
  List<RiwayatModel> _filtered = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';

  static const _filters = [
    'Semua', 'EkspresiKu', 'CaptionKu', 'IsyaratKu', 'IngatKu', 'SimbolKu',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final result = await _service.loadRiwayat();
    if (!mounted) return;
    setState(() {
      _result = result;
      _allData = List.of(result.items);
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    if (_selectedFilter == 'Semua') {
      _filtered = List.from(_allData);
    } else {
      _filtered = _allData.where((r) => r.fitur == _selectedFilter).toList();
    }
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
      _applyFilter();
    });
  }

  Future<void> _deleteRiwayat(RiwayatModel item) async {
    // Hapus dari tampilan dulu; dikembalikan bila server tidak menghapus.
    setState(() {
      _allData.removeWhere((element) => element.id == item.id);
      _filtered.removeWhere((element) => element.id == item.id);
    });

    try {
      await _service.deleteRiwayat(item);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Riwayat berhasil dihapus')),
        );
      }
    } on RiwayatException catch (e) {
      if (!mounted) return;
      setState(() {
        _allData
          ..add(item)
          ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
        _applyFilter();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _openChildProfiles() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const PilihAnakScreen(createIfEmpty: true),
      ),
    );
    if (mounted) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Riwayat', showBack: false),
      body: Column(
        children: [
          _buildFilterChips(),
          const SizedBox(height: 8),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  // ==========================================
  // FILTER CHIPS
  // ==========================================
  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        children: [for (final filter in _filters) _buildFilterChip(filter)],
      ),
    );
  }

  Widget _buildFilterChip(String filter) {
    final active = _selectedFilter == filter;
    final feature = FeatureStyle.of(filter);
    return Semantics(
      selected: active,
      child: Bouncy(
        onTap: () => _onFilterChanged(filter),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.fromLTRB(feature == null ? 18 : 8, 4, 16, 4),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : context.colors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: active ? context.colors.brand : context.colors.line,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              if (feature != null) ...[
                Image.asset(feature.picture, height: 30, excludeFromSemantics: true),
                const SizedBox(width: 6),
              ],
              Text(
                filter,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: active ? Colors.white : context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // CONTENT
  // ==========================================
  Widget _buildContent() {
    final result = _result;
    if (_isLoading || result == null) {
      return const TemanLoading(label: 'Membuka riwayat…');
    }
    switch (result.status) {
      case RiwayatLoadStatus.failed:
        return TemanMessage(
          key: const ValueKey('riwayat_error'),
          mood: MaskotMood.cemas,
          title: 'Gagal memuat riwayat',
          body: result.message ?? 'Coba lagi beberapa saat lagi.',
          actionLabel: 'Coba lagi',
          onAction: _loadData,
        );
      case RiwayatLoadStatus.guest:
        return const TemanMessage(
          key: ValueKey('riwayat_guest'),
          mood: MaskotMood.tidur,
          title: 'Mode tamu',
          body: 'Mode tamu tidak menyimpan riwayat. Masuk dengan akun '
              'terdaftar untuk menyimpan riwayat anak.',
        );
      case RiwayatLoadStatus.noActiveChild:
        return TemanMessage(
          key: const ValueKey('riwayat_no_child'),
          mood: MaskotMood.tidur,
          title: 'Belum ada profil anak aktif',
          body: 'Riwayat disimpan per anak. Pilih atau buat profil anak '
              'terlebih dahulu.',
          actionLabel: 'Pilih / buat profil anak',
          onAction: _openChildProfiles,
        );
      case RiwayatLoadStatus.backendUnavailable:
        return const TemanMessage(
          key: ValueKey('riwayat_unavailable'),
          mood: MaskotMood.cemas,
          title: 'Riwayat tidak tersedia',
          body: 'Aplikasi belum terhubung ke server.',
        );
      case RiwayatLoadStatus.notSignedIn:
        return const TemanMessage(
          key: ValueKey('riwayat_signed_out'),
          mood: MaskotMood.tidur,
          title: 'Belum masuk',
          body: 'Masuk dengan akun terdaftar untuk melihat riwayat.',
        );
      case RiwayatLoadStatus.ok:
        break;
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (result.child != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Riwayat ${result.child!.displayName}',
                key: const ValueKey('riwayat_child_name'),
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.colors.textPrimary),
              ),
            ),
          if (result.truncated) _buildTruncatedBanner(),
          if (_filtered.isEmpty)
            _buildEmptyState()
          else
            for (var i = 0; i < _filtered.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              _buildCard(_filtered[i]),
            ],
        ],
      ),
    );
  }

  Widget _buildTruncatedBanner() {
    return Container(
      key: const ValueKey('riwayat_truncated_banner'),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.accentSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(children: [
        Icon(Icons.info_rounded, size: 20, color: context.colors.textPrimary),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Menampilkan riwayat terbaru',
            style: TextStyle(fontSize: 14, color: context.colors.textPrimary, fontWeight: FontWeight.w700),
          ),
        ),
      ]),
    );
  }

  Widget _buildEmptyState() {
    return TemanMessage(
      key: const ValueKey('riwayat_empty'),
      mood: MaskotMood.tidur,
      title: 'Belum ada riwayat aktivitas',
      body: _selectedFilter == 'Semua'
          ? 'Simpan kalimat dari SimbolKu atau fitur lain, lalu lihat lagi '
              'di sini.'
          : 'Belum ada yang disimpan dari $_selectedFilter.',
    );
  }

  // ==========================================
  // CARD RIWAYAT
  // ==========================================
  Widget _buildCard(RiwayatModel item) {
    final feature = FeatureStyle.of(item.fitur);
    final color = feature?.color ?? TemanColors.light.primarySoft;

    return Dismissible(
      key: Key('${item.source.table}_${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus riwayat ini?'),
            content: const Text('Riwayat yang dihapus tidak bisa dikembalikan.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                child: const Text('Hapus', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        _deleteRiwayat(item);
      },
      child: Bouncy(
        onTap: () => _showDetail(item),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: stickerBox(context),
          child: Row(
            children: [
            PictureTile(
              color: color,
              size: 56,
              asset: feature?.picture,
              icon: Icons.history_rounded,
            ),
            const SizedBox(width: 14),
            // Content
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Fitur badge + waktu; waktunya turun baris bila hurufnya besar.
                SizedBox(width: double.infinity, child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(item.fitur, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  ),
                  Text(_formatWaktu(item.occurredAt),
                    style: TextStyle(fontSize: 12, color: context.colors.textSecondary)),
                ])),
                const SizedBox(height: 8),
                // Judul
                Text(item.judul,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.colors.textPrimary),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                if (item.deskripsi != null && item.deskripsi!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(item.deskripsi!,
                    style: TextStyle(fontSize: 14, color: context.colors.textSecondary),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
                // Status badge
                if (item.status != null && item.status!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildStatusBadge(item.status!),
                ],
              ]),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildStatusBadge(String status) {
    final isSelesai = status.toLowerCase() == 'selesai';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isSelesai ? context.colors.successSoft : context.colors.accentSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(status,
        style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w800,
          color: isSelesai ? context.colors.success : context.colors.warning,
        )),
    );
  }

  // ==========================================
  // DETAIL BOTTOM SHEET
  // ==========================================
  void _showDetail(RiwayatModel item) {
    final feature = FeatureStyle.of(item.fitur);
    final color = feature?.color ?? TemanColors.light.primarySoft;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.75),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Handle
            Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: context.colors.line, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),

            // Header
            Row(children: [
              PictureTile(
                color: color,
                size: 64,
                asset: feature?.picture,
                icon: Icons.history_rounded,
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                  child: Text(item.fitur, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ink)),
                ),
                const SizedBox(height: 8),
                Text(item.judul,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: context.colors.textPrimary)),
              ])),
              IconButton(
                icon: Icon(Icons.delete_outline, color: context.colors.danger),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Hapus riwayat ini?'),
                      content: const Text('Riwayat yang dihapus tidak bisa dikembalikan.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Batal'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                          child: const Text('Hapus', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    if (!mounted) return;
                    Navigator.of(context).pop(); // close bottom sheet
                    _deleteRiwayat(item);
                  }
                },
              ),
            ]),
            const SizedBox(height: 20),

            // Waktu
            _detailRow(Icons.access_time_outlined, 'Waktu', _formatWaktuLengkap(item.occurredAt)),

            // Status
            if (item.status != null && item.status!.isNotEmpty)
              _detailRow(Icons.flag_outlined, 'Status', item.status!),

            // Deskripsi
            if (item.deskripsi != null && item.deskripsi!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Deskripsi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.colors.textSecondary)),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: context.colors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(item.deskripsi!, style: TextStyle(fontSize: 14, color: context.colors.textPrimary, height: 1.5)),
              ),
            ],

            // Detail spesifik fitur
            if (item.detail != null && item.detail!.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Detail', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.colors.textSecondary)),
              const SizedBox(height: 8),
              _buildDetailSection(item),
            ],

            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        Icon(icon, size: 20, color: context.colors.textSecondary),
        const SizedBox(width: 12),
        Text('$label: ', style: TextStyle(fontSize: 13, color: context.colors.textSecondary)),
        Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.textPrimary))),
      ]),
    );
  }

  Widget _buildDetailSection(RiwayatModel item) {
    final detail = item.detail!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: detail.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 120,
                child: Text(_formatKey(e.key),
                  style: TextStyle(fontSize: 13, color: context.colors.textSecondary)),
              ),
              Expanded(
                child: Text('${e.value}',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.textPrimary)),
              ),
            ]),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // HELPERS
  // ==========================================
  String _formatKey(String key) {
    // snake_case to Title Case
    return key.split('_').map((w) => w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');
  }

  String _formatWaktu(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  String _formatWaktuLengkap(DateTime dt) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final jam = dt.hour.toString().padLeft(2, '0');
    final menit = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month]} ${dt.year}, $jam:$menit';
  }
}
