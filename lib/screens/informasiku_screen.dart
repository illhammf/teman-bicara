import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/bouncy.dart';
import '../widgets/info_section.dart';
import '../widgets/pop_in.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_logo.dart';

/// Penjelasan semua fitur. Setiap kartu dibuka dengan ketukan supaya layarnya
/// tidak penuh tulisan.
class InformasikuScreen extends StatelessWidget {
  const InformasikuScreen({super.key});

  static const _infos = [
    _Info(
      title: 'IsyaratKu',
      subtitle: 'Penerjemah Bahasa Isyarat Berbasis AI',
      description:
          'IsyaratKu merupakan fitur utama Teman Bicara yang memanfaatkan teknologi Artificial Intelligence untuk mengenali bahasa isyarat SIBI dan BISINDO melalui kamera smartphone. Hasil pengenalan akan ditampilkan dalam bentuk teks sehingga membantu komunikasi antara pengguna bahasa isyarat dengan orang lain.',
      benefits: [
        'Mengenali bahasa isyarat secara real-time.',
        'Mengubah gerakan tangan menjadi teks.',
        'Membantu komunikasi dan pembelajaran bahasa isyarat.'
      ],
      notes: [
        'Performa dipengaruhi oleh pencahayaan dan posisi tangan.',
        'Hasil terbaik diperoleh ketika satu tangan terlihat jelas oleh kamera.',
        'Hanya mendukung gesture yang tersedia pada aplikasi.'
      ],
    ),
    _Info(
      title: 'EkspresiKu',
      subtitle: 'Text-to-Speech',
      description:
          'EkspresiKu membantu pengguna menyampaikan pesan dengan mengubah teks menjadi suara menggunakan teknologi Text-to-Speech sehingga komunikasi menjadi lebih mudah.',
      benefits: [
        'Mengubah teks menjadi suara.',
        'Membantu komunikasi pengguna tunawicara.',
        'Memudahkan penyampaian pesan kepada orang lain.'
      ],
      notes: [
        'Menggunakan layanan Text-to-Speech bawaan perangkat Android.',
        'Kualitas suara dapat berbeda pada setiap perangkat.'
      ],
    ),
    _Info(
      title: 'CaptionKu',
      subtitle: 'Speech-to-Text',
      description:
          'CaptionKu mengubah suara atau percakapan menjadi teks secara otomatis sehingga membantu pengguna memahami komunikasi secara lebih mudah.',
      benefits: [
        'Mengubah suara menjadi teks.',
        'Membantu komunikasi pengguna tunarungu.',
        'Menampilkan hasil transkripsi secara langsung.'
      ],
      notes: [
        'Akurasi dipengaruhi oleh kondisi lingkungan.',
        'Gunakan suara yang jelas untuk hasil yang lebih optimal.'
      ],
    ),
    _Info(
      title: 'SimbolKu',
      subtitle: 'Komunikasi Menggunakan Simbol',
      description:
          'SimbolKu menyediakan kumpulan simbol dan gambar sebagai media komunikasi alternatif yang membantu pengguna menyampaikan kebutuhan, keinginan, maupun perasaan dengan lebih mudah.',
      benefits: [
        'Menyampaikan pesan melalui simbol visual.',
        'Membantu komunikasi nonverbal.',
        'Mempermudah interaksi sehari-hari.'
      ],
      notes: [
        'Simbol yang tersedia disesuaikan dengan kebutuhan komunikasi pada aplikasi.',
        'Fitur akan terus dikembangkan dengan penambahan simbol baru.'
      ],
    ),
    _Info(
      title: 'IngatKu',
      subtitle: 'Latihan dan Pembelajaran',
      description:
          'IngatKu merupakan media pembelajaran interaktif yang dirancang untuk membantu melatih daya ingat, konsentrasi, dan kemampuan mengenali objek melalui kuis sederhana.',
      benefits: [
        'Melatih daya ingat.',
        'Mengenalkan berbagai objek.',
        'Mendukung proses belajar mandiri.'
      ],
      notes: [
        'Materi latihan disesuaikan dengan konten yang tersedia pada aplikasi.',
        'Tingkat kesulitan dapat berbeda pada setiap latihan.'
      ],
    ),
    _Info(
      title: 'JadwalKu',
      subtitle: 'Pengingat Aktivitas Harian',
      description:
          'JadwalKu membantu pengguna mengatur aktivitas harian melalui jadwal dan notifikasi pengingat sehingga kegiatan sehari-hari dapat dilakukan secara lebih teratur dan mandiri.',
      benefits: [
        'Mengatur jadwal aktivitas harian.',
        'Memberikan pengingat otomatis.',
        'Membantu membangun rutinitas.'
      ],
      notes: [
        'Notifikasi bergantung pada izin yang diberikan pengguna di perangkat Android.',
        'Pastikan izin notifikasi telah diaktifkan agar pengingat dapat berfungsi dengan baik.'
      ],
    ),
    _Info(
      title: 'Tentang Teman Bicara',
      description:
          'Teman Bicara merupakan aplikasi mobile berbasis Artificial Intelligence yang dirancang untuk membantu komunikasi dan aktivitas mandiri penyandang tunarungu, tunawicara, dan tunagrahita. Aplikasi ini menggabungkan teknologi AI dengan antarmuka yang sederhana agar mudah digunakan oleh berbagai kalangan.\n\nPerforma beberapa fitur berbasis AI dapat dipengaruhi oleh kondisi lingkungan, kualitas kamera, pencahayaan, dan kualitas suara yang diterima perangkat. Teman Bicara akan terus dikembangkan untuk memberikan pengalaman penggunaan yang lebih baik di masa mendatang.',
    )
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'InformasiKu'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Ketuk fitur yang ingin kamu kenali.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          for (final (i, info) in _infos.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: PopIn(order: i, child: _InfoCard(info)),
            ),
        ],
      ),
    );
  }
}

class _Info {
  final String title;
  final String? subtitle;
  final String description;
  final List<String> benefits;
  final List<String> notes;

  const _Info({
    required this.title,
    this.subtitle,
    required this.description,
    this.benefits = const [],
    this.notes = const [],
  });
}

class _InfoCard extends StatefulWidget {
  final _Info info;

  const _InfoCard(this.info);

  @override
  State<_InfoCard> createState() => _InfoCardState();
}

class _InfoCardState extends State<_InfoCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final feature = FeatureStyle.of(info.title);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    return Container(
      decoration: stickerBox(context),
      child: Column(
        children: [
          Semantics(
            expanded: _open,
            child: Bouncy(
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    if (feature != null)
                      PictureTile(
                        color: feature.color,
                        asset: feature.picture,
                        size: 72,
                      )
                    else
                      const TemanLogo(size: 72),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info.title,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: context.colors.textPrimary,
                            ),
                          ),
                          if (info.subtitle != null)
                            Text(
                              info.subtitle!,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: context.colors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: _open ? 0.5 : 0,
                      duration: duration,
                      child: Icon(
                        Icons.expand_more_rounded,
                        size: 32,
                        color: context.colors.brand,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child:
                _open ? _details(info) : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _details(_Info info) {
    final heading = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: context.colors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info.description,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: context.colors.textPrimary,
            ),
          ),
          if (info.benefits.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Manfaatnya', style: heading),
            const SizedBox(height: 8),
            for (final benefit in info.benefits)
              InfoBullet(benefit, color: context.colors.success),
          ],
          if (info.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Yang perlu diketahui', style: heading),
            const SizedBox(height: 8),
            for (final note in info.notes)
              InfoBullet(
                note,
                icon: Icons.info_rounded,
                color: context.colors.warning,
              ),
          ],
        ],
      ),
    );
  }
}
