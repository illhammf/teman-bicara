import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/info_section.dart';
import '../widgets/teman_app_bar.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Kebijakan Privasi'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            // Header
            const Text(
              'Privasi pengguna merupakan salah satu prioritas utama Teman Bicara. Halaman ini menjelaskan jenis informasi yang dikumpulkan, tujuan penggunaannya, cara penyimpanan data, serta komitmen kami dalam menjaga keamanan informasi pengguna.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16, height: 1.5, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 32),

            // Card 1 - Informasi yang Dikumpulkan
            InfoSection(
              order: 1,
              title: 'Informasi yang Dikumpulkan',
              icon: Icons.data_usage_outlined,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Teman Bicara hanya mengumpulkan informasi yang diperlukan agar aplikasi dapat berjalan dengan baik.\n\nInformasi yang dapat dikumpulkan meliputi:',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const InfoBullet('Nama pengguna.'),
                  const InfoBullet('Alamat email.'),
                  const InfoBullet(
                      'Riwayat penggunaan fitur yang tersimpan pada akun.'),
                  const InfoBullet(
                      'Informasi perangkat yang diperlukan untuk mendukung fungsi aplikasi.'),
                  const SizedBox(height: 12),
                  const Text(
                    'Aplikasi tidak mengumpulkan informasi pribadi di luar kebutuhan operasional aplikasi.',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 2 - Penggunaan Informasi
            InfoSection(
              order: 2,
              title: 'Penggunaan Informasi',
              icon: Icons.analytics_outlined,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi yang dikumpulkan digunakan untuk:',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const InfoBullet('Mengelola akun pengguna.'),
                  const InfoBullet('Menyimpan riwayat penggunaan aplikasi.'),
                  const InfoBullet('Menampilkan informasi profil pengguna.'),
                  const InfoBullet(
                      'Meningkatkan kualitas layanan dan performa aplikasi.'),
                  const InfoBullet(
                      'Membantu proses pengembangan fitur di masa mendatang.'),
                  const SizedBox(height: 12),
                  const Text(
                    'Informasi pengguna tidak digunakan untuk tujuan pemasaran tanpa persetujuan pengguna.',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 3 - Pemrosesan & Penyimpanan Data
            InfoSection(
              order: 3,
              title: 'Pemrosesan & Penyimpanan Data',
              icon: Icons.memory_outlined,
              content: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Privasi AI (Pemrosesan Lokal):\nKami TIDAK PERNAH merekam, menyimpan, atau mengirimkan rekaman video wajah maupun suara Anda ke server kami. Seluruh pemrosesan kecerdasan buatan dilakukan 100% secara lokal di perangkat Anda.',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Penyimpanan Cloud:\nData profil (nama, email) disimpan menggunakan layanan Supabase yang dilindungi dengan mekanisme keamanan standar industri.',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 4 - Izin Aplikasi & Alarm
            InfoSection(
              order: 4,
              title: 'Izin Aplikasi & Alarm',
              icon: Icons.phonelink_setup_outlined,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Untuk menjalankan fitur Teman Bicara, kami memerlukan izin perangkat:',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const InfoBullet('Kamera untuk mendeteksi bahasa isyarat.'),
                  const InfoBullet('Mikrofon untuk fitur Speech-to-Text.'),
                  const InfoBullet(
                      'Alarm Tepat Waktu (USE_EXACT_ALARM) khusus untuk fitur JadwalKu, agar pengingat berbunyi tepat pada waktunya secara presisi.'),
                  const SizedBox(height: 12),
                  const Text(
                    'Seluruh izin hanya digunakan secara ketat sesuai fungsi yang tersedia.',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 5 - Keamanan Data
            InfoSection(
              order: 5,
              title: 'Keamanan Data',
              icon: Icons.security_outlined,
              content: const Text(
                'Teman Bicara berupaya menjaga keamanan informasi pengguna dengan menerapkan mekanisme penyimpanan data yang sesuai.\n\nMeskipun demikian, tidak ada sistem yang dapat menjamin keamanan secara mutlak. Oleh karena itu, pengguna juga disarankan untuk menjaga kerahasiaan akun dan informasi login masing-masing.',
                style: TextStyle(
                    fontSize: 15, color: AppColors.textPrimary, height: 1.5),
              ),
            ),
            const SizedBox(height: 16),

            // Card Baru - Layanan Pihak Ketiga
            InfoSection(
              order: 6,
              title: 'Layanan Pihak Ketiga',
              icon: Icons.api_outlined,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Aplikasi kami menggunakan layanan pihak ketiga berikut untuk beroperasi:',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const InfoBullet('Google Play Services'),
                  const InfoBullet('Supabase Auth (Otentikasi)'),
                  const InfoBullet('Flutter Text-to-Speech (Google TTS)'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Card 6 - Hak Pengguna
            InfoSection(
              order: 7,
              title: 'Hak Pengguna',
              icon: Icons.gavel_outlined,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengguna memiliki hak untuk:',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  const InfoBullet('Melihat informasi akun.'),
                  const InfoBullet('Memperbarui informasi profil.'),
                  const InfoBullet(
                      'Menghapus akun sesuai mekanisme yang tersedia.'),
                  const InfoBullet(
                      'Menghubungi pengembang apabila memiliki pertanyaan mengenai data pribadi.'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 7 - Perubahan Kebijakan Privasi
            InfoSection(
              order: 8,
              title: 'Perubahan Kebijakan Privasi',
              icon: Icons.update_outlined,
              content: const Text(
                'Kebijakan Privasi ini dapat diperbarui sewaktu-waktu apabila terdapat perubahan pada layanan maupun fitur aplikasi.\n\nVersi terbaru akan selalu tersedia pada halaman ini sehingga pengguna dapat mengetahui informasi kebijakan yang berlaku.',
                style: TextStyle(
                    fontSize: 15, color: AppColors.textPrimary, height: 1.5),
              ),
            ),
            const SizedBox(height: 32),

            // Footer
            const Text(
              'Terakhir diperbarui Juli 2026\nTeman Bicara v1.0.0\n© 2026 Teman Bicara. Seluruh hak cipta dilindungi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
