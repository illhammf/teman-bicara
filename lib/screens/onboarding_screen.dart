import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/pop_in.dart';
import 'auth/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static final _pages = [
    _OnboardingData(
      picture: 'kenalan',
      color: FeatureStyle.jadwalKu.color,
      title: 'Halo, kami Teman Bicara!',
      description:
          'Kami membantu anak menyampaikan apa yang ia mau dan apa yang ia '
          'rasakan.',
    ),
    _OnboardingData(
      picture: 'kartu',
      color: FeatureStyle.simbolKu.color,
      title: 'Ketuk gambar, suaranya keluar',
      description:
          'Susun kartu bergambar menjadi kalimat, lalu aplikasi '
          'mengucapkannya.',
    ),
    _OnboardingData(
      picture: 'bersama',
      color: FeatureStyle.isyaratKu.color,
      title: 'Belajar dan bercerita tiap hari',
      description:
          'Ada juga bahasa isyarat, teks jadi suara, kuis mengingat benda, '
          'dan jadwal harian.',
    ),
  ];

  bool get _isLast => _currentPage == _pages.length - 1;

  void _goTo(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(page);
      return;
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOutCubic,
    );
  }

  void _openLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemBuilder: (_, i) => _OnboardingPage(data: _pages[i]),
                ),
                if (!_isLast)
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: TextButton(
                          onPressed: _openLogin,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                          ),
                          child: const Text('Lewati'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 24),
              child: Row(
                children: [
                  _DotsIndicator(count: _pages.length, current: _currentPage),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          _isLast ? _openLogin : () => _goTo(_currentPage + 1),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            Text(
                              _isLast ? 'Ayo mulai' : 'Lanjut',
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingData {
  final String picture;
  final Color color;
  final String title;
  final String description;

  const _OnboardingData({
    required this.picture,
    required this.color,
    required this.title,
    required this.description,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingData data;

  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: ClipPath(
            clipper: const _BottomCurveClipper(),
            child: Container(
              width: double.infinity,
              color: data.color,
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 40),
              child: PopIn(
                child: Image.asset(
                  'assets/images/perkenalan/${data.picture}.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              child: Column(
                children: [
                  Text(
                    data.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    data.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Tepi bawah melengkung untuk latar gambar.
class _BottomCurveClipper extends CustomClipper<Path> {
  const _BottomCurveClipper();

  @override
  Path getClip(Size size) => Path()
    ..lineTo(0, size.height - 44)
    ..quadraticBezierTo(
      size.width / 2,
      size.height + 32,
      size.width,
      size.height - 44,
    )
    ..lineTo(size.width, 0)
    ..close();

  @override
  bool shouldReclip(_BottomCurveClipper oldClipper) => false;
}

class _DotsIndicator extends StatelessWidget {
  final int count;
  final int current;

  const _DotsIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Halaman ${current + 1} dari $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              width: i == current ? 30 : 12,
              height: 12,
              decoration: BoxDecoration(
                color: i == current ? AppColors.primary : const Color(0xFFD5CCF3),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
        ],
      ),
    );
  }
}
