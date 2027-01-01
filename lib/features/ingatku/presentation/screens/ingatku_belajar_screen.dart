import 'package:flutter/material.dart';
import '../../domain/entities/ingatku_entity.dart';
import '../widgets/ingatku_cached_image.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/feature_style.dart';
import '../../../../widgets/pop_in.dart';
import '../../../../widgets/sticker_box.dart';
import '../../../../widgets/teman_app_bar.dart';
import '../../../../widgets/teman_message.dart';
import '../../../../widgets/teman_progress_bar.dart';

class IngatkuBelajarScreen extends StatefulWidget {
  final String kategori;
  final List<IngatkuEntity> items;

  const IngatkuBelajarScreen({
    super.key,
    required this.kategori,
    required this.items,
  });

  @override
  State<IngatkuBelajarScreen> createState() => _IngatkuBelajarScreenState();
}

class _IngatkuBelajarScreenState extends State<IngatkuBelajarScreen> {
  int _currentIndex = 0;

  void _nextItem() {
    if (_currentIndex < widget.items.length - 1) {
      setState(() {
        _currentIndex++;
      });
    } else {
      Navigator.pop(context); // Kembali ke kategori
    }
  }

  void _prevItem() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Scaffold(
        appBar: TemanAppBar(title: widget.kategori),
        body: const TemanMessage(
          mood: MaskotMood.tidur,
          title: 'Belum ada benda di sini',
        ),
      );
    }

    final item = widget.items[_currentIndex];
    final total = widget.items.length;
    final isFirst = _currentIndex == 0;
    final isLast = _currentIndex == total - 1;
    final howToUse = item.caraPenggunaan ?? '';

    return Scaffold(
      appBar: TemanAppBar(title: widget.kategori),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: TemanProgressBar(value: (_currentIndex + 1) / total),
                  ),
                  Text(
                    '${_currentIndex + 1} dari $total',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                // Benda baru selalu dimulai dari gambarnya.
                key: ValueKey(_currentIndex),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  spacing: 16,
                  children: [
                    PopIn(
                      child: AspectRatio(
                        aspectRatio: 1.15,
                        child: Container(
                          decoration: stickerBox(context, radius: 30),
                          padding: const EdgeInsets.all(20),
                          child: IngatkuCachedImage(
                            imageUrl: item.gambarUrl,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      item.namaObjek,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 32,
                        height: 1.2,
                        color: context.colors.textPrimary,
                      ),
                    ),
                    _InfoCard(
                      title: 'Gunanya',
                      content: item.deskripsi,
                      icon: Icons.lightbulb_rounded,
                      color: FeatureStyle.jadwalKu.color,
                    ),
                    if (howToUse.isNotEmpty)
                      _InfoCard(
                        title: 'Cara memakainya',
                        content: howToUse,
                        icon: Icons.pan_tool_rounded,
                        color: FeatureStyle.isyaratKu.color,
                      ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                spacing: 12,
                children: [
                  OutlinedButton(
                    onPressed: isFirst ? null : _prevItem,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(64, 58),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 28,
                      semanticLabel: 'Sebelumnya',
                    ),
                  ),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextItem,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isLast ? AppColors.accent : AppColors.primary,
                        foregroundColor:
                            isLast ? AppColors.ink : Colors.white,
                        minimumSize: const Size(0, 58),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          children: [
                            Text(
                              isLast ? 'Selesai belajar' : 'Selanjutnya',
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isLast
                                  ? Icons.star_rounded
                                  : Icons.arrow_forward_rounded,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String content;
  final IconData icon;
  final Color color;

  const _InfoCard({
    required this.title,
    required this.content,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: stickerBox(context),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PictureTile(color: color, icon: icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.colors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
