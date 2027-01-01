import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/kontak_pendamping_model.dart';
import '../services/profile_service.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_message.dart';
import '../widgets/teman_loading.dart';

class KontakPendampingScreen extends StatefulWidget {
  const KontakPendampingScreen({super.key});
  @override
  State<KontakPendampingScreen> createState() => _KontakPendampingScreenState();
}

class _KontakPendampingScreenState extends State<KontakPendampingScreen> {
  final ProfileService _service = ProfileService();
  List<KontakPendampingModel> _kontakList = [];
  bool _isLoading = true;
  bool _loadFailed = false;

  static const _hubunganOptions = ['Orang Tua', 'Wali', 'Guru', 'Saudara', 'Lainnya'];

  @override
  void initState() {
    super.initState();
    _loadKontak();
  }

  Future<void> _loadKontak() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _loadFailed = false; });
    try {
      _kontakList = await _service.getKontakPendamping();
    } catch (e) {
      debugPrint('Kontak pendamping gagal dimuat (${e.runtimeType}).');
      _loadFailed = true;
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _showAddEditDialog({KontakPendampingModel? existing}) {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final teleponCtrl = TextEditingController(text: existing?.nomorTelepon ?? '');
    String hubungan = existing?.hubungan ?? _hubunganOptions.first;
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    bool saveFailed = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Container(
            padding: EdgeInsets.only(
              left: 24, right: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(existing != null ? 'Edit Kontak Pendamping' : 'Tambah Kontak Pendamping',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.colors.textPrimary)),
                  const SizedBox(height: 24),

                  // Nama
                  Text('Nama Pendamping', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.textSecondary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: namaCtrl,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama tidak boleh kosong' : null,
                    decoration: _inputDecor('Masukkan nama', Icons.person_outline),
                  ),
                  const SizedBox(height: 16),

                  // Telepon
                  Text('Nomor Telepon', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.textSecondary)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: teleponCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Nomor telepon tidak boleh kosong' : null,
                    decoration: _inputDecor('Masukkan nomor telepon', Icons.phone_outlined),
                  ),
                  const SizedBox(height: 16),

                  // Hubungan
                  Text('Hubungan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.textSecondary)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: hubungan,
                    items: _hubunganOptions.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                    onChanged: (v) { if (v != null) setSheetState(() => hubungan = v); },
                    decoration: _inputDecor(null, Icons.group_outlined),
                  ),
                  const SizedBox(height: 28),

                  // Di dalam lembar ini, karena SnackBar tertutup lembarnya.
                  if (saveFailed) ...[
                    Text('Kontak belum tersimpan. Periksa koneksi internet, lalu coba lagi.',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: context.colors.danger)),
                    const SizedBox(height: 12),
                  ],

                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: saving ? null : () async {
                        if (!formKey.currentState!.validate()) return;
                        setSheetState(() { saving = true; saveFailed = false; });
                        try {
                          if (existing != null) {
                            await _service.updateKontakPendamping(
                              id: existing.id!, nama: namaCtrl.text.trim(),
                              nomorTelepon: teleponCtrl.text.trim(), hubungan: hubungan);
                          } else {
                            await _service.addKontakPendamping(
                              nama: namaCtrl.text.trim(),
                              nomorTelepon: teleponCtrl.text.trim(), hubungan: hubungan);
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                          _loadKontak();
                        } catch (e) {
                          debugPrint('Kontak pendamping gagal disimpan (${e.runtimeType}).');
                          // Lembar bisa saja sudah digeser tutup saat menunggu.
                          if (ctx.mounted) {
                            setSheetState(() { saving = false; saveFailed = true; });
                          }
                        }
                      },
                      child: saving
                        ? const TemanDots()
                        : Text(existing != null ? 'Simpan' : 'Tambah',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ]),
              ),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecor(String? hint, IconData icon) {
    return InputDecoration(hintText: hint, prefixIcon: Icon(icon));
  }

  Future<void> _deleteKontak(KontakPendampingModel kontak) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kontak'),
        content: Text('Yakin ingin menghapus kontak "${kontak.nama}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: TextStyle(color: context.colors.danger)),
          ),
        ],
      ),
    );
    if (confirm == true && kontak.id != null) {
      try {
        await _service.deleteKontakPendamping(kontak.id!);
        _loadKontak();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Kontak belum terhapus. Periksa koneksi internet, lalu coba lagi.')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Kontak Pendamping'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const TemanLoading(label: 'Memuat kontak…');
    }
    if (_loadFailed) {
      return TemanMessage(
        mood: MaskotMood.cemas,
        title: 'Kontak belum bisa dimuat',
        body: 'Periksa koneksi internet, lalu coba lagi.',
        actionLabel: 'Coba lagi',
        onAction: _loadKontak,
      );
    }
    if (_kontakList.isEmpty) {
      return const TemanMessage(
        mood: MaskotMood.tidur,
        title: 'Belum ada kontak pendamping',
        body: 'Tambahkan kontak orang tua, wali, atau guru.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
      itemCount: _kontakList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (ctx, i) {
        final k = _kontakList[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: stickerBox(context),
          child: Row(children: [
            PictureTile(
              color: FeatureStyle.values[i % FeatureStyle.values.length].color,
              icon: Icons.person_rounded,
              size: 52,
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(k.nama, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: context.colors.textPrimary)),
              const SizedBox(height: 4),
              Text(k.nomorTelepon, style: TextStyle(fontSize: 15, color: context.colors.textSecondary)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: context.colors.primarySoft, borderRadius: BorderRadius.circular(8)),
                child: Text(k.hubungan, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.colors.brand)),
              ),
            ])),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'edit') _showAddEditDialog(existing: k);
                if (v == 'delete') _deleteKontak(k);
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Row(children: [
                  Icon(Icons.edit, size: 18, color: context.colors.brand), SizedBox(width: 8), Text('Edit')])),
                PopupMenuItem(value: 'delete', child: Row(children: [
                  Icon(Icons.delete, size: 18, color: context.colors.danger), SizedBox(width: 8),
                  Text('Hapus', style: TextStyle(color: context.colors.danger))])),
              ],
            ),
          ]),
        );
      },
    );
  }
}
