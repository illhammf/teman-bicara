import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/info_section.dart';
import '../widgets/teman_app_bar.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Kredit & Lisensi'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Apresiasi & Aset Pihak Ketiga',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Aplikasi Teman Bicara dibangun dan didukung oleh berbagai teknologi serta aset kreatif dari pihak ketiga. Kami mengucapkan terima kasih atas dukungan mereka.',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            InfoSection(
              order: 1,
              title: 'Pixabay',
              subtitle: 'Audio & Sound Effects',
              content: const Text(
                  'Seluruh efek suara, notifikasi, dan alarm yang digunakan dalam fitur JadwalKu dan aplikasi disediakan bebas royalti oleh komunitas Pixabay.',
                  style: TextStyle(
                      fontSize: 15, height: 1.5, color: AppColors.textPrimary)),
              icon: Icons.music_note_rounded,
            ),
            const SizedBox(height: 16),
            InfoSection(
              order: 2,
              title: 'Supabase',
              subtitle: 'Backend & Database Services',
              content: const Text(
                  'Teman Bicara menggunakan Supabase sebagai infrastruktur backend untuk mengelola autentikasi dan database secara aman.',
                  style: TextStyle(
                      fontSize: 15, height: 1.5, color: AppColors.textPrimary)),
              icon: Icons.cloud_done_rounded,
            ),
            const SizedBox(height: 16),
            InfoSection(
              order: 3,
              title: 'MediaPipe (Google)',
              subtitle: 'Artificial Intelligence & Machine Learning',
              content: const Text(
                  'Pengenalan bahasa isyarat SIBI dan BISINDO di aplikasi ini ditenagai oleh model Hand Tracking MediaPipe dari Google.',
                  style: TextStyle(
                      fontSize: 15, height: 1.5, color: AppColors.textPrimary)),
              icon: Icons.memory_rounded,
            ),
            const SizedBox(height: 16),
            InfoSection(
              order: 4,
              title: 'Nunito',
              subtitle: 'Huruf tampilan',
              content: const Text(
                  'Huruf Nunito dibuat oleh The Nunito Project Authors dan dipakai dengan lisensi SIL Open Font License 1.1.',
                  style: TextStyle(
                      fontSize: 15, height: 1.5, color: AppColors.textPrimary)),
              icon: Icons.text_fields_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
