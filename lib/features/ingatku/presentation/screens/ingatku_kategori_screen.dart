import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ingatku_provider.dart';
import 'ingatku_belajar_screen.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/feature_style.dart';
import '../../../../widgets/bouncy.dart';
import '../../../../widgets/pop_in.dart';
import '../../../../widgets/sticker_box.dart';
import '../../../../widgets/teman_app_bar.dart';
import '../../../../widgets/teman_message.dart';
import '../../../../widgets/teman_loading.dart';
import '../../domain/entities/ingatku_entity.dart';

class IngatkuKategoriScreen extends StatelessWidget {
  const IngatkuKategoriScreen({super.key});

  IconData _getIconForKategori(String kategori) {
    if (kategori.contains('Rumah')) return Icons.home_rounded;
    if (kategori.contains('Sekolah')) return Icons.school_rounded;
    if (kategori.contains('Dapur')) return Icons.restaurant_rounded;
    if (kategori.contains('Kebersihan')) return Icons.cleaning_services_rounded;
    return Icons.category_rounded;
  }

  static final _colors = [
    FeatureStyle.captionKu.color,
    FeatureStyle.ekspresiKu.color,
    FeatureStyle.ingatKu.color,
    FeatureStyle.isyaratKu.color,
    FeatureStyle.simbolKu.color,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TemanAppBar(title: 'Mau belajar apa?'),
      body: Consumer<IngatkuProvider>(
        builder: (context, provider, child) {
          final kategoriList = provider.kategoriList;

          if (kategoriList.isEmpty && provider.isLoading) {
            return const TemanLoading(label: 'Memuat kategori…');
          }
          if (kategoriList.isEmpty) {
            return const TemanMessage(
              mood: MaskotMood.tidur,
              title: 'Data tidak tersedia',
              body: 'Sambungkan internet, lalu perbarui data di layar IngatKu.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: kategoriList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 18),
            itemBuilder: (context, index) {
              final kategori = kategoriList[index];
              return PopIn(
                order: index.clamp(0, 6),
                child: _buildKategoriCard(
                  context,
                  kategori,
                  provider.getDataByKategori(kategori),
                  _colors[index % _colors.length],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildKategoriCard(
    BuildContext context,
    String kategori,
    List<IngatkuEntity> items,
    Color color,
  ) {
    return Bouncy(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => IngatkuBelajarScreen(
            kategori: kategori,
            items: items,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: stickerBox(context, color: color, radius: 28, edge: edgeOf(color)),
        child: Row(
          children: [
            PictureTile(
              color: Colors.white,
              size: 72,
              icon: _getIconForKategori(kategori),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kategori,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 21,
                      height: 1.2,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    '${items.length} benda',
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.play_circle_fill_rounded,
              size: 44,
              color: AppColors.ink,
            ),
          ],
        ),
      ),
    );
  }
}
