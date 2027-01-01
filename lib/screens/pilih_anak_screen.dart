import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../services/active_child_store.dart';
import '../services/child_profile_service.dart';
import '../services/supabase_service.dart';
import 'welcome_profile_screen.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/bouncy.dart';
import '../widgets/pop_in.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_loading.dart';

/// Memilih, mengganti, atau menambah profil anak.
///
/// Ditutup dengan [ChildProfile] yang dipilih (sudah menjadi anak aktif), atau
/// `null` bila pengguna kembali tanpa memilih.
class PilihAnakScreen extends StatefulWidget {
  /// Daftar yang sudah dimuat (dari gerbang). `null` = dimuat di layar ini.
  final List<ChildProfile>? initialChildren;

  /// Dibuka dari gerbang setelah login.
  final bool fromGate;

  /// Langsung membuka form "Buat profil anak" bila belum ada anak.
  final bool createIfEmpty;

  const PilihAnakScreen({
    super.key,
    this.initialChildren,
    this.fromGate = false,
    this.createIfEmpty = false,
  });

  @override
  State<PilihAnakScreen> createState() => _PilihAnakScreenState();
}

class _PilihAnakScreenState extends State<PilihAnakScreen> {
  final _service = ChildProfileService();
  final _store = const ActiveChildStore();

  List<ChildProfile>? _children;
  ChildProfile? _active;
  String? _error;
  bool _loading = false;
  bool _autoOpened = false;

  @override
  void initState() {
    super.initState();
    _children = widget.initialChildren;
    _loadActive();
    if (_children == null) {
      _load();
    } else {
      _maybeOpenCreate();
    }
  }

  Future<void> _loadActive() async {
    final user = SupabaseService().currentUser;
    if (user == null) return;
    final active = await _store.get(user.id);
    if (mounted) setState(() => _active = active);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final children = await _service.listChildren();
      if (!mounted) return;
      setState(() {
        _children = children;
        _loading = false;
      });
      _maybeOpenCreate();
    } on ChildProfileException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _maybeOpenCreate() {
    if (!widget.createIfEmpty || _autoOpened) return;
    if (_children?.isEmpty != true) return;
    _autoOpened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _add();
    });
  }

  Future<void> _select(ChildProfile child) async {
    final user = SupabaseService().currentUser;
    if (user == null) return;
    await _store.set(user.id, child);
    if (mounted) Navigator.of(context).pop(child);
  }

  /// "Nanti saja" dari gerbang: diingat per akun supaya pemilih tidak muncul
  /// setiap aplikasi dibuka.
  Future<void> _skip() async {
    final user = SupabaseService().currentUser;
    if (user != null) await _store.setSetupSkipped(user.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _add() async {
    final created = await Navigator.of(context).push<ChildProfile>(
      MaterialPageRoute(
        builder: (_) => WelcomeProfileScreen(knownChildren: _children),
      ),
    );
    if (created != null && mounted) Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TemanAppBar(title: 'Profil Anak', showBack: !widget.fromGate),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_loading && _children == null) {
      return const TemanLoading(label: 'Memuat profil anak…');
    }

    final children = _children;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(
          widget.fromGate
              ? 'Pilih profil anak yang akan memakai aplikasi ini.'
              : 'Riwayat disimpan untuk profil anak yang aktif.',
          style: TextStyle(fontSize: 16, color: context.colors.textSecondary),
        ),
        const SizedBox(height: 16),
        if (_error != null) ...[
          _ErrorBox(message: _error!, onRetry: _loading ? null : _load),
          if (_active != null) ...[
            const SizedBox(height: 12),
            Text(
              'Anak aktif tersimpan di perangkat ini: ${_active!.displayName}',
              style: TextStyle(fontSize: 15, color: context.colors.textSecondary),
            ),
          ],
          const SizedBox(height: 16),
        ],
        if (children != null && children.isEmpty && _error == null)
          Column(
            children: [
              Image.asset(
                'assets/images/maskot/tidur.png',
                height: 130,
                excludeFromSemantics: true,
              ),
              const SizedBox(height: 10),
              Text(
                'Belum ada profil anak.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: context.colors.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        if (children != null)
          for (final (i, child) in children.indexed) ...[
            _ChildTile(
              order: i,
              child: child,
              active: child.id == _active?.id,
              onTap: () => _select(child),
            ),
            const SizedBox(height: 12),
          ],
        if (children != null) ...[
          const SizedBox(height: 4),
          OutlinedButton.icon(
            key: const Key('add_child_button'),
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: Text(children.isEmpty ? 'Buat profil anak' : 'Tambah anak'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
          ),
        ],
        if (widget.fromGate) ...[
          const SizedBox(height: 8),
          TextButton(
            key: const Key('picker_skip_button'),
            onPressed: _skip,
            child: const Text('Nanti saja'),
          ),
        ],
      ],
    );
  }
}

class _ChildTile extends StatelessWidget {
  final int order;
  final ChildProfile child;
  final bool active;
  final VoidCallback onTap;

  const _ChildTile({
    required this.order,
    required this.child,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = FeatureStyle.values;
    return PopIn(
      order: order,
      child: Bouncy(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: stickerBox(context, 
            edge: active ? AppColors.primary : context.colors.line,
          ),
          child: Row(
            children: [
              PictureTile(
                color: colors[order % colors.length].color,
                icon: Icons.face_rounded,
                size: 56,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  child.displayName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textPrimary,
                  ),
                ),
              ),
              if (active)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Aktif',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  size: 28,
                  color: context.colors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorBox({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.dangerSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: TextStyle(color: context.colors.danger)),
          const SizedBox(height: 8),
          TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}
