import 'package:flutter/material.dart';
import '../services/active_child_store.dart';
import '../services/supabase_service.dart';
import '../services/profile_service.dart';
import '../services/auth_error_message.dart';
import '../services/auth_service.dart';
import 'akun_saya_screen.dart';
import 'edit_profil_screen.dart';
import 'kontak_pendamping_screen.dart';
import 'keamanan_akun_screen.dart';
import 'pilih_anak_screen.dart';
import 'privacy_policy_screen.dart';
import 'tentang_inkusense_screen.dart';
import 'credits_screen.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/display_settings.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/user_avatar.dart';
import '../widgets/teman_loading.dart';
import '../services/backend_status.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileService _profileService = ProfileService();
  final AuthService _authService = AuthService();
  bool _isLoggingOut = false;

  // Data dinamis
  String _bergabungSejak = '-';
  String _lastSignIn = '-';
  String? _activeChildName;

  @override
  void initState() {
    super.initState();
    _loadActivityData();
    _loadActiveChild();
  }

  /// Anak aktif dibaca dari perangkat (per akun), jadi tetap tampil offline.
  Future<void> _loadActiveChild() async {
    final user = SupabaseService().currentUser;
    final child = (user == null || user.isAnonymous)
        ? null
        : await const ActiveChildStore().get(user.id);
    if (mounted) setState(() => _activeChildName = child?.displayName);
  }

  Future<void> _openChildProfiles() async {
    final user = SupabaseService().currentUser;
    if (user == null || user.isAnonymous) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Profil anak hanya untuk akun terdaftar. '
            'Mode tamu tidak menyimpan profil anak.'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => const PilihAnakScreen()));
    await _loadActiveChild();
  }

  void _loadActivityData() {
    _bergabungSejak = _profileService.getBergabungSejak();
    _lastSignIn = _profileService.getLastSignIn();
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Keluar',
                style: TextStyle(color: context.colors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isLoggingOut = true);
    try {
      // Navigasi ke layar login ditangani listener sesi di main.dart.
      await _authService.signOut();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal logout. ${authErrorMessage(e)}'),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
    if (mounted) setState(() => _isLoggingOut = false);
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final hp = sw < 360 ? 16.0 : 24.0;
    final isAnonymous =
        SupabaseService().currentUser?.isAnonymous ?? false;

    return Scaffold(
      appBar: const TemanAppBar(title: 'Profil', showBack: false),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hp, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isAnonymous),
            const SizedBox(height: 24),

            // ============================
            // SECTION 1: AKUN SAYA
            // ============================
            _sectionTitle('Akun Saya'),
            const SizedBox(height: 12),
            _card([
              _menuItem(
                icon: Icons.person_outline,
                title: 'Informasi Pribadi',
                  color: FeatureStyle.ekspresiKu.color,
                subtitle: 'Lihat data diri Anda',
                onTap: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const InformasiPribadiScreen()));
                  _loadActivityData(); // refresh data saat kembali
                },
              ),
              _divider(),
              if (isAnonymous)
                _menuItem(
                  icon: Icons.app_registration,
                  title: 'Daftar Akun Permanen',
                  subtitle: 'Simpan data dengan akun',
                  color: AppColors.accent,
                  onTap: _logout,
                )
              else
                _menuItem(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profil',
                  color: FeatureStyle.simbolKu.color,
                  subtitle: 'Ubah foto dan data diri',
                  onTap: () async {
                    final changed = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const EditProfilScreen()));
                    if (changed == true) _loadActivityData();
                  },
                ),
            ]),
            const SizedBox(height: 28),

            // ============================
            // SECTION: PROFIL ANAK
            // ============================
            _sectionTitle('Profil Anak'),
            const SizedBox(height: 12),
            _card([
              _menuItem(
                key: const ValueKey('profile_child_menu'),
                icon: Icons.child_care_rounded,
                color: FeatureStyle.jadwalKu.color,
                title: isAnonymous
                    ? 'Profil Anak'
                    : (_activeChildName == null
                        ? 'Belum ada anak aktif'
                        : 'Anak aktif: $_activeChildName'),
                subtitle: isAnonymous
                    ? 'Tidak tersedia dalam mode tamu'
                    : 'Ganti atau tambah profil anak',
                onTap: _openChildProfiles,
              ),
            ]),
            const SizedBox(height: 28),

            // ============================
            // SECTION: TAMPILAN & SUARA
            // ============================
            _sectionTitle('Tampilan & Suara'),
            const SizedBox(height: 12),
            _card(const [DisplaySettings()]),
            const SizedBox(height: 28),

            // ============================
            // SECTION 2: KONTAK PENDAMPING
            // ============================
            _sectionTitle('Kontak Pendamping'),
            const SizedBox(height: 12),
            _card([
              _menuItem(
                icon: Icons.contact_phone_outlined,
                title: 'Kelola Kontak Pendamping',
                  color: FeatureStyle.isyaratKu.color,
                subtitle: 'Tambah, ubah, atau hapus kontak',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const KontakPendampingScreen())),
              ),
            ]),
            const SizedBox(height: 28),

            // ============================
            // SECTION 3: KEAMANAN AKUN & PRIVASI
            // ============================
            _sectionTitle('Keamanan Akun & Privasi'),
            const SizedBox(height: 12),
            _card([
              if (!isAnonymous) ...[
                _menuItem(
                  icon: Icons.shield_outlined,
                  title: 'Pengaturan Keamanan',
                  color: FeatureStyle.captionKu.color,
                  subtitle: 'Password, email & keamanan akun',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const KeamananAkunScreen())),
                ),
                _divider(),
              ],
              _menuItem(
                icon: Icons.privacy_tip_outlined,
                title: 'Privasi & Kebijakan',
                  color: FeatureStyle.ingatKu.color,
                subtitle: 'Syarat dan ketentuan Teman Bicara',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PrivacyPolicyScreen())),
              ),
              _divider(),
              _menuItem(
                icon: Icons.info_outline,
                title: 'Tentang Teman Bicara',
                  color: FeatureStyle.simbolKu.color,
                subtitle: 'Informasi aplikasi dan pengembang',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const TentangInkusenseScreen())),
              ),
              _divider(),
              _menuItem(
                icon: Icons.verified_user_outlined,
                title: 'Kredit & Lisensi',
                  color: FeatureStyle.jadwalKu.color,
                subtitle: 'Daftar lisensi pihak ketiga (Pixabay, dll)',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CreditsScreen())),
              ),
            ]),
            const SizedBox(height: 28),

            // ============================
            // SECTION 4: AKTIVITAS AKUN (read-only)
            // ============================
            _sectionTitle('Aktivitas Akun'),
            const SizedBox(height: 12),
            _card([
              _menuItem(
                icon: Icons.calendar_today_outlined,
                title: 'Bergabung Sejak',
                  color: FeatureStyle.isyaratKu.color,
                subtitle: _bergabungSejak,
                showArrow: false,
              ),
              _divider(),
              _menuItem(
                icon: Icons.phone_android_outlined,
                title: 'Login Terakhir',
                  color: FeatureStyle.ekspresiKu.color,
                subtitle: _lastSignIn,
                showArrow: false,
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: context.colors.successSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.circle, color: context.colors.success, size: 8),
                    SizedBox(width: 6),
                    Text('Akun Aktif',
                        style: TextStyle(
                            color: context.colors.success,
                            fontSize: 10,
                            fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 28),

            // ============================
            // TOMBOL LOGOUT
            // ============================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoggingOut ? null : _logout,
                icon: _isLoggingOut
                    ? const TemanDots(size: 7)
                    : const Icon(Icons.logout_rounded),
                label: const Text('Keluar Akun'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.dangerSoft,
                  foregroundColor: context.colors.danger,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ========== Helper Widgets ==========

  Widget _buildHeader(bool isAnonymous) {
    final meta = BackendStatus.isSupabaseAvailable
        ? _profileService.getUserMetadata()
        : const <String, dynamic>{};
    final name = meta['full_name']?.toString() ?? '';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: stickerBox(context, 
        color: AppColors.primary,
        radius: 28,
        edge: edgeOf(AppColors.primary),
      ),
      child: Row(
        children: [
          UserAvatar(asset: meta['avatar_url']?.toString() ?? '', size: 68),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isNotEmpty ? name : (isAnonymous ? 'Tamu' : 'Pengguna'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAnonymous
                      ? 'Masuk sebagai tamu'
                      : 'Akun pendamping Teman Bicara',
                  style: const TextStyle(fontSize: 15, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(title,
      style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: context.colors.textPrimary));

  Widget _card(List<Widget> children) => Container(
        decoration: stickerBox(context),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: Column(children: children),
        ),
      );

  Widget _divider() => const Divider(indent: 20, endIndent: 20, height: 1.5);

  Widget _menuItem({
    Key? key,
    required IconData icon,
    required String title,
    required String subtitle,
    bool showArrow = true,
    Widget? trailing,
    VoidCallback? onTap,
    required Color color,
  }) {
    final sw = MediaQuery.of(context).size.width;
    return ListTile(
      key: key,
      contentPadding:
          EdgeInsets.symmetric(horizontal: sw < 360 ? 12 : 16, vertical: 6),
      leading: PictureTile(color: color, size: 46, icon: icon),
      title: Text(title,
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary),
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 14, color: context.colors.textSecondary),
          maxLines: 2,
          overflow: TextOverflow.ellipsis),
      trailing: trailing ??
          (showArrow
              ? Icon(Icons.chevron_right_rounded,
                  size: 26, color: context.colors.outline)
              : null),
      onTap: onTap,
    );
  }
}
