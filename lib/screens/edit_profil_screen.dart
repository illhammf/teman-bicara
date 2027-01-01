import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_error_message.dart';
import '../services/profile_service.dart';
import '../constants/app_colors.dart';
import '../widgets/bouncy.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/user_avatar.dart';

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});
  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final ProfileService _profileService = ProfileService();
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _isSaving = false;

  final String _avaMale = 'assets/images/avatar_cowok.png';
  final String _avaFemale = 'assets/images/avatar_cewek.png';
  String? _selectedAvatar;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final meta = _profileService.getUserMetadata();
    final profile = await _profileService.getProfile();
    
    final data = {
      ...meta,
      if (profile != null) ...profile,
    };
    
    if (mounted) {
      setState(() {
        _namaCtrl.text = data['full_name']?.toString() ?? '';
        _phoneCtrl.text = data['phone']?.toString() ?? '';

        final currentAvatar = data['avatar_url']?.toString();
        if (currentAvatar == _avaMale || currentAvatar == _avaFemale) {
          _selectedAvatar = currentAvatar;
        }
      });
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await _profileService.updateProfile(
        fullName: _namaCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        avatarUrl: _selectedAvatar,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 12),
              Text('Profil berhasil diperbarui!'),
            ]),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is ProfileUpdateException
                ? e.message
                : 'Gagal menyimpan. ${authErrorMessage(e)}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final hp = sw < 360 ? 16.0 : 24.0;

    return Scaffold(
      appBar: const TemanAppBar(title: 'Edit Profil'),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hp, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              const Center(
                child: Text(
                  'Pilih gambar profilmu',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildAvatarOption(_avaMale, 'Laki-laki'),
                  _buildAvatarOption(_avaFemale, 'Perempuan'),
                ],
              ),
              const SizedBox(height: 32),

              const Text('Nama Lengkap', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              _field(_namaCtrl, 'Masukkan nama lengkap', Icons.person_outline,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama tidak boleh kosong' : null,
                formatters: [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]'))]),
              const SizedBox(height: 24),

              const Text('Nomor Telepon', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              _field(_phoneCtrl, 'Masukkan nomor telepon', Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                formatters: [FilteringTextInputFormatter.digitsOnly]),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                    ? const SizedBox(width: 24, height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5))
                    : const Text('Simpan perubahan',
                        style: TextStyle(fontSize: 17)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, IconData icon, {
    TextInputType? keyboardType, String? Function(String?)? validator,
    List<TextInputFormatter>? formatters,
  }) {
    return TextFormField(
      controller: ctrl, keyboardType: keyboardType, validator: validator,
      inputFormatters: formatters,
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
    );
  }

  Widget _buildAvatarOption(String assetPath, String label) {
    final isSelected = _selectedAvatar == assetPath;
    
    return Semantics(
      selected: isSelected,
      child: Bouncy(
        onTap: () => setState(() => _selectedAvatar = assetPath),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: UserAvatar(asset: assetPath, size: 104),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
