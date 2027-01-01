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
            Text(
              'Teman Bicara merupakan aplikasi mobile berbasis Artificial Intelligence (AI) yang dikembangkan untuk membantu komunikasi dan aktivitas mandiri penyandang tunarungu, tunawicara, dan tunagrahita. Aplikasi ini menghadirkan berbagai solusi berbasis teknologi untuk mendukung komunikasi yang lebih mudah, mandiri, dan inklusif melalui antarmuka yang sederhana serta mudah digunakan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: context.colors.textPrimary,
              ),
            ),
            const SizedBox(height: 28),

            // Card 1 - Tentang Aplikasi
            InfoSection(
              order: 1,
              title: 'Tentang Aplikasi',
              icon: Icons.info_outline,
              content: Text(
                'Teman Bicara adalah aplikasi edukasi dan aksesibilitas sederhana yang dilengkapi dengan 6 fitur interaktif (IsyaratKu, EkspresiKu, CaptionKu, SimbolKu, IngatKu, dan JadwalKu). Aplikasi ini dibangun menggunakan framework Flutter dan ditenagai oleh model Machine Learning TensorFlow Lite untuk mendeteksi gestur tangan secara waktu nyata (real-time).',
                style: TextStyle(
                    fontSize: 15, color: context.colors.textPrimary, height: 1.5),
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
                  _buildInfoRow(context, 'Nama Aplikasi', 'Teman Bicara'),
                  _buildInfoRow(context, 'Versi', 'v1.0.0'),
                  _buildInfoRow(context, 'Platform', 'Android'),
                  _buildInfoRow(context, 'Kategori', 'Pendidikan & Teknologi Asistif'),
                  _buildInfoRow(context, 'Bahasa', 'Indonesia', isLast: true),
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
                  _buildInfoRow(context, 'Tim Pengembang', 'Teman Bicara Project'),
                  _buildInfoRow(context, 'Tahun Rilis', '2026'),
                  _buildInfoRow(context, 'Hak Cipta', '© Teman Bicara Project',
                      isLast: true),
                  const SizedBox(height: 12),
                  Text(
                    'Aplikasi ini dikembangkan sebagai bagian dari penelitian akademik untuk mendukung pemanfaatan teknologi Artificial Intelligence dalam menciptakan solusi yang lebih inklusif bagi penyandang disabilitas.',
                    style: TextStyle(
                        fontSize: 15,
                        color: context.colors.textPrimary,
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
                  _buildChip(context, 'Flutter'),
                  _buildChip(context, 'Dart'),
                  _buildChip(context, 'TensorFlow Lite'),
                  _buildChip(context, 'MediaPipe Hands'),
                  _buildChip(context, 'Artificial Intelligence (AI)'),
                  _buildChip(context, 'Android SDK'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Footer
            Text(
              'Teman Bicara v1.0.0\n© 2026 Teman Bicara. Seluruh hak cipta dilindungi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textSecondary,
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

  Widget _buildInfoRow(BuildContext context, String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: TextStyle(
                    fontSize: 15, color: context.colors.textSecondary)),
          ),
          Text(':',
              style: TextStyle(fontSize: 15, color: context.colors.textSecondary)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: context.colors.textPrimary)),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: context.colors.primarySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.colors.brand.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: context.colors.brand,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
