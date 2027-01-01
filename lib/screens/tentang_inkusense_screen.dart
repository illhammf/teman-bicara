import 'package:flutter/material.dart';
import '../widgets/app_name_text.dart';
import '../constants/app_colors.dart';
import '../widgets/info_section.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_maskot.dart';

class TentangInkusenseScreen extends StatelessWidget {
  const TentangInkusenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Tentang Teman Bicara'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            TemanMaskot(size: 150, onTap: () {}),
            const SizedBox(height: 4),
            const AppNameText(),
            const SizedBox(height: 12),
            const Text(
              'Teman Bicara merupakan aplikasi mobile berbasis Artificial Intelligence (AI) yang dikembangkan untuk membantu komunikasi dan aktivitas mandiri penyandang tunarungu, tunawicara, dan tunagrahita. Aplikasi ini menghadirkan berbagai solusi berbasis teknologi untuk mendukung komunikasi yang lebih mudah, mandiri, dan inklusif melalui antarmuka yang sederhana serta mudah digunakan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 28),

            // Card 1 - Tentang Aplikasi
            InfoSection(
              order: 1,
              title: 'Tentang Aplikasi',
              icon: Icons.info_outline,
              content: const Text(
                'Teman Bicara adalah aplikasi edukasi dan aksesibilitas sederhana yang dilengkapi dengan 6 fitur interaktif (IsyaratKu, EkspresiKu, CaptionKu, SimbolKu, IngatKu, dan JadwalKu). Aplikasi ini dibangun menggunakan framework Flutter dan ditenagai oleh model Machine Learning TensorFlow Lite untuk mendeteksi gestur tangan secara waktu nyata (real-time).',
                style: TextStyle(
                    fontSize: 15, color: AppColors.textPrimary, height: 1.5),
              ),
            ),
            const SizedBox(height: 16),

            // Card 2 - Informasi Aplikasi
            InfoSection(
              order: 2,
              title: 'Informasi Aplikasi',
              icon: Icons.app_settings_alt_outlined,
              content: Column(
                children: [
                  _buildInfoRow('Nama Aplikasi', 'Teman Bicara'),
                  _buildInfoRow('Versi', 'v1.0.0'),
                  _buildInfoRow('Platform', 'Android'),
                  _buildInfoRow('Kategori', 'Pendidikan & Teknologi Asistif'),
                  _buildInfoRow('Bahasa', 'Indonesia', isLast: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 3 - Pengembang
            InfoSection(
              order: 3,
              title: 'Pengembang',
              icon: Icons.code,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow('Tim Pengembang', 'Teman Bicara Project'),
                  _buildInfoRow('Tahun Rilis', '2026'),
                  _buildInfoRow('Hak Cipta', '© Teman Bicara Project',
                      isLast: true),
                  const SizedBox(height: 12),
                  const Text(
                    'Aplikasi ini dikembangkan sebagai bagian dari penelitian akademik untuk mendukung pemanfaatan teknologi Artificial Intelligence dalam menciptakan solusi yang lebih inklusif bagi penyandang disabilitas.',
                    style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                        height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card 4 - Teknologi yang Digunakan
            InfoSection(
              order: 4,
              title: 'Teknologi yang Digunakan',
              icon: Icons.memory,
              content: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildChip('Flutter'),
                  _buildChip('Dart'),
                  _buildChip('TensorFlow Lite'),
                  _buildChip('MediaPipe Hands'),
                  _buildChip('Artificial Intelligence (AI)'),
                  _buildChip('Android SDK'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Footer
            const Text(
              'Teman Bicara v1.0.0\n© 2026 Teman Bicara. Seluruh hak cipta dilindungi.',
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

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 15, color: AppColors.textSecondary)),
          ),
          const Text(':',
              style: TextStyle(fontSize: 15, color: AppColors.textSecondary)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
