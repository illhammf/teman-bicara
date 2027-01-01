import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'onboarding_screen.dart';
import 'child_gate_screen.dart';
import '../services/backend_status.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../services/child_gate.dart';
import '../widgets/app_name_text.dart';
import '../widgets/pop_in.dart';
import '../widgets/teman_maskot.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  void _start() {
    // Backend belum tersedia: lanjut ke onboarding.
    if (!BackendStatus.isSupabaseAvailable) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
        ),
      );
      return;
    }

    // Backend tersedia: periksa sesi login.
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      final nama = session.user.userMetadata?['full_name']
              ?.toString() ??
          'Pengguna';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ChildGateScreen(
            nama: nama,
            mode: ChildGateMode.appStart,
          ),
        ),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Sama dengan latar ikon dan layar pembuka Android, jadi menyambung.
      backgroundColor: AppColors.primary,
      body: AnnotatedRegion(
        value: purpleSystemBars,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TemanMaskot(size: 230, onTap: () {}),
                          const SizedBox(height: 20),
                          const PopIn(
                            order: 9,
                            child: AppNameText(fontSize: 46, color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          const PopIn(
                            order: 11,
                            child: Text(
                              'Bicara lewat gambar, suara, dan isyarat',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                PopIn(
                  order: 14,
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _start,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.ink,
                        minimumSize: const Size(0, 60),
                        textStyle: const TextStyle(
                          fontFamily: appFontFamily,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: const Text('Mulai sekarang'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
