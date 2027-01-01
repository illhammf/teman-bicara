import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/child_profile.dart';
import '../services/active_child_store.dart';
import '../services/child_profile_service.dart';
import '../services/supabase_service.dart';
import '../constants/app_colors.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/teman_maskot.dart';

/// Layar membuat profil anak. Hanya meminta nama panggilan: tanpa usia atau
/// diagnosis (`DATABASE_DESIGN.md` 6.1).
///
/// Ditutup dengan hasil [ChildProfile] (anak baru, sudah menjadi anak aktif)
/// atau `null` (Nanti saja / Batal).
class WelcomeProfileScreen extends StatefulWidget {
  /// Daftar anak sebelum membuat profil. Bila koneksi putus saat membuat,
  /// daftar dimuat ulang dan dibandingkan dengan ini untuk memastikan apakah
  /// profil ternyata sudah tersimpan. `null` = dimuat dulu sebelum membuat.
  final List<ChildProfile>? knownChildren;

  /// Dibuka dari gerbang setelah login: tombol "Nanti saja" diingat per akun.
  final bool fromGate;

  const WelcomeProfileScreen({
    super.key,
    this.knownChildren,
    this.fromGate = false,
  });

  @override
  State<WelcomeProfileScreen> createState() => _WelcomeProfileScreenState();
}

class _WelcomeProfileScreenState extends State<WelcomeProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _service = ChildProfileService();
  final _store = const ActiveChildStore();

  Set<String>? _knownIds;
  bool _busy = false;

  /// True setelah koneksi putus saat membuat dan daftar anak belum berhasil
  /// dimuat ulang. Selama itu pengguna tidak boleh mencoba membuat lagi.
  bool _mustCheckAgain = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _knownIds = widget.knownChildren?.map((c) => c.id).toSet();
  }

  @override
  void dispose() {
    _namaController.dispose();
    super.dispose();
  }

  void _setBusy(bool value, {String? message}) {
    if (!mounted) return;
    setState(() {
      _busy = value;
      _message = message;
    });
  }

  Future<void> _finish(ChildProfile child) async {
    final user = SupabaseService().currentUser;
    if (user != null) await _store.set(user.id, child);
    if (mounted) Navigator.of(context).pop(child);
  }

  Future<void> _onSimpan() async {
    if (_busy || _mustCheckAgain) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final name = _namaController.text.trim();
    _setBusy(true);

    if (_knownIds == null) {
      try {
        _knownIds = (await _service.listChildren()).map((c) => c.id).toSet();
      } on ChildProfileException catch (e) {
        _setBusy(false, message: e.message);
        return;
      }
    }

    try {
      final child = await _service.createChild(name);
      await _finish(child);
    } on ChildProfileException catch (e) {
      if (e.kind == ChildProfileError.connection) {
        await _checkWhetherCreated(name);
      } else {
        _setBusy(false, message: e.message);
      }
    }
  }

  /// RPC tidak diulang otomatis. Setelah koneksi putus, daftar anak dimuat
  /// ulang lebih dulu: bila profil ternyata sudah tersimpan, profil itu dipakai.
  Future<void> _checkWhetherCreated(String name) async {
    _setBusy(true, message: 'Memeriksa apakah profil sudah tersimpan…');
    try {
      final children = await _service.listChildren();
      final known = _knownIds ?? const <String>{};
      final added = children.where((c) => !known.contains(c.id)).toList();
      if (added.isNotEmpty) {
        final sameName = added.where((c) => c.displayName == name);
        await _finish(sameName.isNotEmpty ? sameName.last : added.last);
        return;
      }
      _knownIds = children.map((c) => c.id).toSet();
      _mustCheckAgain = false;
      _setBusy(
        false,
        message: 'Koneksi terputus dan profil belum tersimpan. '
            'Silakan coba simpan lagi.',
      );
    } on ChildProfileException {
      _mustCheckAgain = true;
      _setBusy(
        false,
        message: 'Koneksi terputus. Belum bisa dipastikan apakah profil sudah '
            'tersimpan. Periksa koneksi, lalu ketuk Periksa ulang.',
      );
    }
  }

  Future<void> _onNantiSaja() async {
    if (_busy) return;
    final user = SupabaseService().currentUser;
    if (widget.fromGate && user != null) {
      await _store.setSetupSkipped(user.id);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Layar mengecil saat keyboard muncul; isi digulir dari bawah sehingga
      // kolom nama dan tombol tetap terlihat di atas keyboard.
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        // Panel ungu sampai ke tepi bawah layar.
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
            final mascotSize = (constraints.maxHeight * 0.26).clamp(0.0, 190.0);
            final showMascot = !keyboardOpen && mascotSize >= 72;

            return SingleChildScrollView(
              reverse: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          keyboardOpen ? 16 : 40,
                          24,
                          keyboardOpen ? 8 : 16,
                        ),
                        child: Column(
                          children: [
                            const SpeechBubble(
                              padding: EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 14,
                              ),
                              child: Text(
                                'Kenalan dulu, yuk!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 26,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (showMascot) ...[
                              const SizedBox(height: 8),
                              TemanMaskot(size: mascotSize, onTap: () {}),
                            ],
                          ],
                        ),
                      ),
                      _BottomCard(
                        formKey: _formKey,
                        namaController: _namaController,
                        compact: keyboardOpen,
                        busy: _busy,
                        mustCheckAgain: _mustCheckAgain,
                        message: _message,
                        fromGate: widget.fromGate,
                        onSimpan: _onSimpan,
                        onCheckAgain: () => _checkWhetherCreated(
                          _namaController.text.trim(),
                        ),
                        onNantiSaja: _onNantiSaja,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BottomCard extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController namaController;
  final bool compact;
  final bool busy;
  final bool mustCheckAgain;
  final String? message;
  final bool fromGate;
  final VoidCallback onSimpan;
  final VoidCallback onCheckAgain;
  final VoidCallback onNantiSaja;

  const _BottomCard({
    required this.formKey,
    required this.namaController,
    required this.compact,
    required this.busy,
    required this.mustCheckAgain,
    required this.message,
    required this.fromGate,
    required this.onSimpan,
    required this.onCheckAgain,
    required this.onNantiSaja,
  });

  @override
  Widget build(BuildContext context) {
    final gap = compact ? 12.0 : 24.0;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        28,
        compact ? 20 : 32,
        28,
        (compact ? 8 : 20) + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('child_name_field'),
              controller: namaController,
              enabled: !busy && !mustCheckAgain,
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => onSimpan(),
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp(r"[\p{L}\p{M} .'\-]", unicode: true),
                ),
                LengthLimitingTextInputFormatter(
                  ChildProfileService.maxNameLength,
                ),
              ],
              validator: ChildProfileService.validateName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Nama panggilan anak',
                prefixIcon: Icon(Icons.face_rounded),
                // Di atas latar ungu, pesan salah isi berwarna putih.
                errorStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (message != null) ...[
              SizedBox(height: compact ? 8 : 12),
              Text(
                message!,
                key: const Key('child_form_message'),
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
            SizedBox(height: gap),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: ElevatedButton(
                key: const Key('child_save_button'),
                onPressed: busy ? null : (mustCheckAgain ? onCheckAgain : onSimpan),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.textPrimary,
                ),
                child: busy
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        mustCheckAgain ? 'Periksa ulang' : 'Simpan',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18),
                      ),
              ),
            ),
            SizedBox(height: compact ? 4 : 8),
            TextButton(
              key: const Key('child_skip_button'),
              onPressed: busy ? null : onNantiSaja,
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(fromGate ? 'Nanti saja' : 'Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
