import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../services/auth_error_message.dart';
import '../utils/auth_validators.dart';
import '../constants/app_colors.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_loading.dart';

class KeamananAkunScreen extends StatefulWidget {
  const KeamananAkunScreen({super.key});
  @override
  State<KeamananAkunScreen> createState() => _KeamananAkunScreenState();
}

class _KeamananAkunScreenState extends State<KeamananAkunScreen> {
  final ProfileService _profileService = ProfileService();
  bool _isProcessing = false;

  void _showChangePasswordDialog() {

    final newPwCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showModalBottomSheet(
      context: context, isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Container(
          padding: EdgeInsets.only(left: 24, right: 24, bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Ubah Password', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: context.colors.textPrimary)),
            const SizedBox(height: 24),
            TextFormField(controller: newPwCtrl, obscureText: true,
              validator: validateNewPassword,
              decoration: _inputDecor('Password Baru', Icons.lock_outline)),
            const SizedBox(height: 16),
            TextFormField(controller: confirmCtrl, obscureText: true,
              validator: (v) { if (v != newPwCtrl.text) return 'Password tidak cocok'; return null; },
              decoration: _inputDecor('Konfirmasi Password', Icons.lock_outline)),
            const SizedBox(height: 28),
            SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
              onPressed: saving ? null : () async {
                if (!formKey.currentState!.validate()) return;
                set(() => saving = true);
                try {
                  await _profileService.updatePassword(newPwCtrl.text.trim());
                  if (ctx.mounted) { Navigator.pop(ctx); _showSuccess('Password berhasil diubah!'); }
                } catch (e) { _showError('Gagal mengubah password. ${authErrorMessage(e)}'); }
                set(() => saving = false);
              },
              child: saving ? const TemanDots()
                : const Text('Simpan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            )),
          ]))),
        ),
      ),
    );
  }


  /// Hapus akun belum tersedia (menunggu penghapusan sisi server, 03C-5).
  /// Tidak ada konfirmasi "hapus permanen" karena tidak ada yang dihapus, dan
  /// pengguna tidak dikeluarkan dari akun.
  Future<void> _deleteAccount() async {
    setState(() => _isProcessing = true);
    String message = AccountDeletionUnavailableException.defaultMessage;
    try {
      await _profileService.deleteAccount();
    } on AccountDeletionUnavailableException catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _isProcessing = false);
    await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
      key: const ValueKey('delete_account_unavailable'),
      title: const Text('Hapus akun belum tersedia'),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Mengerti')),
      ],
    ));
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Row(children: [
      const Icon(Icons.check_circle, color: Colors.white, size: 20), const SizedBox(width: 12), Expanded(child: Text(msg))]),
      backgroundColor: AppColors.success,));
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),
      backgroundColor: AppColors.danger,));
  }

  InputDecoration _inputDecor(String hint, IconData icon) => InputDecoration(hintText: hint, prefixIcon: Icon(icon));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Keamanan Akun'),
      body: _isProcessing
        ? const TemanLoading(label: 'Sedang diproses…')
        : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Container(
            decoration: stickerBox(context),
            child: Material(type: MaterialType.transparency, child: Column(children: [
              _item(Icons.lock_outline, 'Ubah Password', 'Ganti password akun Anda', context.colors.textPrimary, onTap: _showChangePasswordDialog),
              _divider(),
              _item(Icons.delete_outline, 'Hapus Akun', 'Hapus akun dan semua data Anda',
                context.colors.danger, iconColor: context.colors.danger, onTap: _deleteAccount),
            ])),
          ),
        ),
    );
  }

  Widget _item(IconData icon, String title, String sub, Color textColor, {Color? iconColor, VoidCallback? onTap}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: PictureTile(
        color: iconColor != null
            ? TemanColors.light.dangerSoft
            : TemanColors.light.primarySoft,
        icon: icon,
      ),
      title: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: textColor)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 4),
        child: Text(sub, style: TextStyle(fontSize: 14, color: context.colors.textSecondary))),
      trailing: Icon(Icons.chevron_right_rounded, color: context.colors.textSecondary),
      onTap: onTap,
    );
  }

  Widget _divider() => Padding(padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Divider(color: context.colors.line, height: 1));
}
