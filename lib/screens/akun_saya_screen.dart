import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/pop_in.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/user_avatar.dart';
import '../widgets/teman_loading.dart';

/// Screen Informasi Pribadi - menampilkan data dari Supabase Auth
/// Data bersifat read-only, untuk edit gunakan EditProfilScreen
class InformasiPribadiScreen extends StatefulWidget {
  const InformasiPribadiScreen({super.key});
  @override
  State<InformasiPribadiScreen> createState() => _InformasiPribadiScreenState();
}

class _InformasiPribadiScreenState extends State<InformasiPribadiScreen> {
  final ProfileService _service = ProfileService();
  bool _isLoading = true;
  Map<String, dynamic> _data = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final metaData = _service.getUserMetadata();
    final profileData = await _service.getProfile();
    
    _data = {
      ...metaData,
      if (profileData != null) ...profileData,
    };
    
    // Sedikit delay agar loading terasa natural
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) setState(() => _isLoading = false);
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    try {
      final d = DateTime.parse(raw);
      const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
      return '${d.day} ${months[d.month]} ${d.year}';
    } catch (_) { return '-'; }
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    final hp = sw < 360 ? 16.0 : 24.0;

    return Scaffold(
      appBar: const TemanAppBar(title: 'Informasi Pribadi'),
      body: _isLoading
        ? const TemanLoading(label: 'Memuat data…')
        : RefreshIndicator(
            onRefresh: _loadData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: hp, vertical: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Avatar card
                Center(
                  child: Column(children: [
                    PopIn(
                      child: UserAvatar(
                        asset: _data['avatar_url']?.toString() ?? '',
                        size: 112,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(_data['full_name']?.toString().isNotEmpty == true ? _data['full_name'].toString() : 'Pengguna Teman Bicara',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: context.colors.textPrimary)),

                  ]),
                ),
                const SizedBox(height: 28),

                // Info card
                Container(
                  padding: EdgeInsets.all(sw < 360 ? 14 : 20),
                  decoration: stickerBox(context),
                  child: Column(children: [
                    _infoRow(FeatureStyle.simbolKu.color, Icons.person_outline, 'Nama Lengkap',
                      _data['full_name']?.toString().isNotEmpty == true ? _data['full_name'].toString() : '-'),
                    _div(),
                    _infoRow(FeatureStyle.ekspresiKu.color, Icons.email_outlined, 'Email',
                      _data['email']?.toString().isNotEmpty == true ? _data['email'].toString() : '-'),
                    _div(),
                    _infoRow(FeatureStyle.isyaratKu.color, Icons.phone_outlined, 'Nomor Telepon',
                      _data['phone']?.toString().isNotEmpty == true ? _data['phone'].toString() : 'Belum diisi'),
                    _div(),
                    _infoRow(FeatureStyle.jadwalKu.color, Icons.calendar_today_outlined, 'Bergabung Sejak',
                      _formatDate(_data['created_at']?.toString())),
                  ]),
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
    );
  }

  Widget _infoRow(Color color, IconData icon, String label, String value) {
    final sw = MediaQuery.of(context).size.width;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [
        PictureTile(color: color, icon: icon, size: sw < 360 ? 42 : 48),
        SizedBox(width: sw < 360 ? 12 : 16),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 13, color: context.colors.textSecondary)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: sw < 360 ? 15 : 16, fontWeight: FontWeight.w800, color: context.colors.textPrimary),
            overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }

  Widget _div() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Divider(color: context.colors.line, height: 24));
}
