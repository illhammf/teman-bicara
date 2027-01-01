import 'package:flutter/material.dart';
import 'ekspresiku_screen.dart';
import 'captionku_screen.dart';
import 'jadwalku_screen.dart';
import '../features/ingatku/presentation/screens/ingatku_dashboard_screen.dart';
import 'profile_screen.dart';
import 'riwayat_screen.dart';
import 'bantuanku_screen.dart';
import '../pages/simbolku_page.dart';
import '../features/isyaratku/screens/isyaratku_screen.dart';
import 'package:flutter/services.dart';
import 'informasiku_screen.dart';
import '../services/profile_service.dart';
import '../services/backend_status.dart';
import '../models/child_profile.dart';
import '../services/child_gate.dart';
import 'child_gate_screen.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/bouncy.dart';
import '../widgets/pop_in.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_maskot.dart';
import '../widgets/teman_nav_bar.dart';
import '../widgets/user_avatar.dart';

class HomeScreen extends StatefulWidget {
  final String nama;

  /// Pemeriksaan anak aktif di latar belakang (dari gerbang anak). Bila
  /// selesai dengan daftar anak, anak aktif sudah tidak ada: alur pemilihan
  /// dibuka lagi.
  final Future<List<ChildProfile>?>? activeChildCheck;

  const HomeScreen({super.key, required this.nama, this.activeChildCheck});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.activeChildCheck?.then(_onActiveChildChecked);
  }

  void _onActiveChildChecked(List<ChildProfile>? children) {
    if (children == null || !mounted) return;
    // Hanya bila Home sedang tampil; bila pengguna sudah membuka fitur lain,
    // pilihan yang sudah dihapus membuat simpan riwayat meminta profil anak.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Profil anak aktif tidak ditemukan lagi. Silakan pilih ulang.'),
      behavior: SnackBarBehavior.floating,
    ));
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ChildGateScreen(
        nama: widget.nama,
        mode: ChildGateMode.afterLogin,
        preloaded: children,
      ),
    ));
  }

  void _selectTab(int index) => setState(() => _currentIndex = index);

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _openFeature(FeatureStyle feature) => _open(switch (feature) {
        FeatureStyle.simbolKu => const SimbolkuPage(),
        FeatureStyle.isyaratKu => const IsyaratkuScreen(),
        FeatureStyle.captionKu => const CaptionkuScreen(),
        FeatureStyle.ekspresiKu => const EkspresikuScreen(),
        FeatureStyle.ingatKu => const IngatkuDashboardScreen(),
        FeatureStyle.jadwalKu => const JadwalkuScreen(),
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: switch (_currentIndex) {
            1 => const RiwayatScreen(),
            2 => const BantuankuScreen(),
            3 => const ProfileScreen(),
            _ => _HomeTab(
                fallbackName: widget.nama,
                onOpenFeature: _openFeature,
                onOpenInfo: () => _open(const InformasikuScreen()),
              ),
          },
        ),
      ),
      bottomNavigationBar: TemanNavBar(index: _currentIndex, onTap: _selectTab),
    );
  }
}

class _HomeTab extends StatefulWidget {
  final String fallbackName;
  final ValueChanged<FeatureStyle> onOpenFeature;
  final VoidCallback onOpenInfo;

  const _HomeTab({
    required this.fallbackName,
    required this.onOpenFeature,
    required this.onOpenInfo,
  });

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  /// Kata-kata maskot, berganti setiap kali diketuk.
  static const _greetings = [
    'Mau bicara apa hari ini?',
    'Ketuk SimbolKu untuk menyusun kalimat!',
    'Aku siap mendengarkan kamu.',
    'Hebat, kamu sudah datang!',
  ];
  int _greeting = 0;

  void _nextGreeting() =>
      setState(() => _greeting = (_greeting + 1) % _greetings.length);

  @override
  Widget build(BuildContext context) {
    final margin = MediaQuery.sizeOf(context).width < 360 ? 16.0 : 20.0;
    const gap = 14.0;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(margin, 14, margin, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTopBar(),
            const SizedBox(height: 14),
            _buildGreeting(),
            const SizedBox(height: 18),
            PopIn(
              child: _BoardTile(
                onTap: () => widget.onOpenFeature(FeatureStyle.simbolKu),
              ),
            ),
            const SizedBox(height: gap + 4),
            _buildRow(FeatureStyle.isyaratKu, FeatureStyle.captionKu, 1),
            const SizedBox(height: gap + 4),
            _buildRow(FeatureStyle.ekspresiKu, FeatureStyle.ingatKu, 3),
            const SizedBox(height: gap + 4),
            PopIn(
              order: 5,
              child: _WideTile(
                feature: FeatureStyle.jadwalKu,
                onTap: () => widget.onOpenFeature(FeatureStyle.jadwalKu),
              ),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: widget.onOpenInfo,
              icon: const Icon(Icons.lightbulb_rounded),
              label: const Text('Kenali semua fitur'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(FeatureStyle left, FeatureStyle right, int order) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          for (final (i, feature) in [left, right].indexed)
            Expanded(
              child: PopIn(
                order: order + i,
                child: _FeatureTile(
                  feature: feature,
                  onTap: () => widget.onOpenFeature(feature),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    final meta = BackendStatus.isSupabaseAvailable
        ? ProfileService().getUserMetadata()
        : const <String, dynamic>{};
    final avatar = meta['avatar_url']?.toString() ?? '';
    final fullName = meta['full_name']?.toString() ?? '';

    return Row(
      children: [
        UserAvatar(asset: avatar, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Hai, ${fullName.isEmpty ? widget.fallbackName : fullName}!',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        IconButton(
          onPressed: SystemNavigator.pop,
          tooltip: 'Tutup aplikasi',
          icon: const Icon(
            Icons.power_settings_new_rounded,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Row(
      children: [
        TemanMaskot(size: 104, onTap: _nextGreeting),
        const SizedBox(width: 4),
        Expanded(
          child: GestureDetector(
            onTap: _nextGreeting,
            child: SpeechBubble(
              tail: BubbleTail.left,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.centerLeft,
                child: PopIn(
                  key: ValueKey(_greeting),
                  child: Text(
                    _greetings[_greeting],
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// SimbolKu, fitur utama: paling besar dan satu-satunya yang ungu.
class _BoardTile extends StatelessWidget {
  final VoidCallback onTap;

  const _BoardTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const feature = FeatureStyle.simbolKu;
    return Bouncy(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
        decoration: stickerBox(
          color: AppColors.primary,
          radius: 30,
          edge: edgeOf(AppColors.primary),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FittedLine(
                    feature.title,
                    const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    feature.tagline,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const _FittedLine(
                      'Mulai bicara',
                      TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Image.asset(feature.picture, width: 148, excludeFromSemantics: true),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final FeatureStyle feature;
  final VoidCallback onTap;

  const _FeatureTile({required this.feature, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        decoration: stickerBox(
          color: feature.color,
          radius: 28,
          edge: edgeOf(feature.color),
        ),
        child: Column(
          children: [
            Image.asset(feature.picture, height: 92, excludeFromSemantics: true),
            const SizedBox(height: 6),
            _FittedLine(feature.title, _titleStyle),
            Text(
              feature.tagline,
              textAlign: TextAlign.center,
              style: _taglineStyle,
            ),
          ],
        ),
      ),
    );
  }
}

class _WideTile extends StatelessWidget {
  final FeatureStyle feature;
  final VoidCallback onTap;

  const _WideTile({required this.feature, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 18, 10),
        decoration: stickerBox(
          color: feature.color,
          radius: 28,
          edge: edgeOf(feature.color),
        ),
        child: Row(
          children: [
            Image.asset(feature.picture, height: 76, excludeFromSemantics: true),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FittedLine(feature.title, _titleStyle),
                  Text(feature.tagline, style: _taglineStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _titleStyle = TextStyle(
  fontSize: 20,
  fontWeight: FontWeight.w800,
  color: AppColors.textPrimary,
);
const _taglineStyle = TextStyle(
  fontSize: 14,
  height: 1.2,
  fontWeight: FontWeight.w700,
  color: AppColors.textPrimary,
);

/// Satu baris yang mengecil bila ruangnya sempit, tidak pernah terpotong.
class _FittedLine extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _FittedLine(this.text, this.style);

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, style: style, maxLines: 1),
      );
}
