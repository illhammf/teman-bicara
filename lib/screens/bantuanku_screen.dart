import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_colors.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_maskot.dart';

class BantuankuScreen extends StatefulWidget {
  const BantuankuScreen({super.key});

  @override
  State<BantuankuScreen> createState() => _BantuankuScreenState();
}

class _BantuankuScreenState extends State<BantuankuScreen> {
  final List<ExpansibleController> _tileControllers =
      List.generate(11, (_) => ExpansibleController());

  Future<void> _openTelegram() async {
    final Uri url = Uri.parse('https://t.me/Valeeearf');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka Telegram')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'BantuanKu', showBack: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TemanMaskot(size: 92, onTap: () {}),
                const SizedBox(width: 4),
                Expanded(
                  child: SpeechBubble(
                    tail: BubbleTail.left,
                    child: Text(
                      'Ada yang bingung? Cari jawabannya di sini, ya.',
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildFaqSection(),
            const SizedBox(height: 16),
            _buildContactCard(),
            const SizedBox(height: 20),
            Text(
              'Teman Bicara adalah purwarupa tahap awal untuk tujuan edukasi '
              'dan masih terus disempurnakan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pertanyaan yang sering muncul',
          style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary),
        ),
        const SizedBox(height: 16),
        _buildExpansionTile(0, 'Bagaimana cara menggunakan IsyaratKu?', [
          'Masuk ke menu IsyaratKu.',
          'Berikan izin kamera apabila diminta.',
          'Pastikan pencahayaan cukup.',
          'Arahkan satu tangan ke kamera.',
          'Lakukan gesture sesuai yang tersedia.',
          'Hasil akan muncul secara otomatis.',
        ]),
        _buildExpansionTile(1, 'Bagaimana cara menggunakan CaptionKu?', [
          'Masuk ke CaptionKu.',
          'Berikan izin mikrofon.',
          'Ketuk Mulai.',
          'Mulai berbicara.',
          'Hasil akan muncul sebagai teks.',
        ]),
        _buildExpansionTile(2, 'Bagaimana cara menggunakan EkspresiKu?', [
          'Ketik pesan.',
          'Ketuk Bacakan.',
          'Aplikasi akan membacakan teks.',
        ]),
        _buildExpansionTile(3, 'Bagaimana cara menggunakan SimbolKu?', [
          'Pilih kategori.',
          'Pilih simbol.',
          'Simbol akan menyampaikan pesan.',
        ]),
        _buildExpansionTile(4, 'Bagaimana cara menggunakan IngatKu?', [
          'Pilih latihan.',
          'Jawab seluruh soal.',
          'Lihat hasil latihan.',
        ]),
        _buildExpansionTile(5, 'Bagaimana cara menggunakan JadwalKu?', [
          'Tambahkan aktivitas.',
          'Tentukan tanggal.',
          'Tentukan waktu.',
          'Simpan jadwal.',
        ]),
        _buildExpansionTile(
            6,
            'Mengapa IsyaratKu tidak mendeteksi gesture?',
            [
              'Kemungkinan disebabkan oleh:',
              '• Pencahayaan kurang.',
              '• Posisi tangan kurang jelas.',
              '• Gesture belum tersedia.',
              '• Kamera tidak fokus.',
            ],
            isList: false),
        _buildExpansionTile(
            7,
            'Mengapa CaptionKu kurang akurat?',
            [
              'Kemungkinan disebabkan oleh:',
              '• Lingkungan bising.',
              '• Mikrofon kurang jelas.',
              '• Pengucapan kurang jelas.',
            ],
            isList: false),
        _buildExpansionTile(
            8,
            'Bagaimana jika saya lupa password?',
            [
              'Kalau masih masuk di HP ini, ganti lewat Profil, lalu Pengaturan Keamanan, lalu ubah password.',
              'Kalau sudah keluar, aplikasi ini belum bisa mengirim email reset password.',
            ],
            isList: false),
        _buildExpansionTile(
            9,
            'Apakah aplikasi membutuhkan internet?',
            [
              'Beberapa fitur dapat digunakan tanpa internet, sedangkan fitur akun dan sinkronisasi data memerlukan koneksi internet.',
            ],
            isList: false),
        _buildExpansionTile(
            10,
            'Sejauh mana keakuratan hasil deteksi pada aplikasi ini?',
            [
              'Teman Bicara saat ini masih berupa purwarupa (prototype) sederhana. Tingkat keakuratan deteksi pada fitur IsyaratKu dan CaptionKu dapat bervariasi, karena sangat dipengaruhi oleh faktor eksternal seperti kualitas kamera, kondisi pencahayaan, serta kejernihan suara yang ditangkap mikrofon perangkat Anda.',
            ],
            isList: false),
      ],
    );
  }

  Widget _buildExpansionTile(int index, String title, List<String> content,
      {bool isList = true}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: stickerBox(context, radius: 20),
      // Supaya riak ketukan terlihat di atas warna kartu.
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          controller: _tileControllers[index],
          shape: const Border(),
          title: Text(
            title,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.colors.textPrimary),
          ),
          iconColor: context.colors.brand,
          collapsedIconColor: context.colors.textSecondary,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          onExpansionChanged: (expanded) {
            if (expanded) {
              for (int i = 0; i < _tileControllers.length; i++) {
                if (i != index && _tileControllers[i].isExpanded) {
                  _tileControllers[i].collapse();
                }
              }
            }
          },
          children: [
            if (isList && content.length > 1)
              ...content.asMap().entries.map((entry) =>
                  _buildListBullet('${entry.key + 1}. ${entry.value}'))
            else
              ...content.map((text) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(text,
                        style: TextStyle(
                            fontSize: 15, color: context.colors.textPrimary, height: 1.5)),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildListBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 15, color: context.colors.textPrimary, height: 1.5))),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: stickerBox(context, 
        color: AppColors.primary,
        edge: edgeOf(AppColors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Masih butuh bantuan?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Ceritakan kendalanya ke pengembang lewat Telegram.',
            style: TextStyle(fontSize: 15, color: Colors.white, height: 1.4),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _openTelegram,
            icon: const Icon(Icons.telegram, size: 24),
            label: const Text('Hubungi lewat Telegram'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
