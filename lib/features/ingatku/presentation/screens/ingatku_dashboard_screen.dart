import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ingatku_provider.dart';
import 'ingatku_kategori_screen.dart';
import 'ingatku_kuis_screen.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/feature_style.dart';
import '../../../../widgets/pop_in.dart';
import '../../../../widgets/sticker_box.dart';
import '../../../../widgets/teman_app_bar.dart';
import '../../../../widgets/teman_message.dart';

class IngatkuDashboardScreen extends StatefulWidget {
  const IngatkuDashboardScreen({super.key});

  @override
  State<IngatkuDashboardScreen> createState() => _IngatkuDashboardScreenState();
}

class _IngatkuDashboardScreenState extends State<IngatkuDashboardScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = Provider.of<IngatkuProvider>(context, listen: false);
      provider.fetchData(); // Hanya fetch jika kosong, atau gunakan cache
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IngatkuProvider>(
      builder: (context, provider, child) {
        final syncing = provider.isLoading && provider.semuaData.isNotEmpty;
        return Scaffold(
          appBar: TemanAppBar.feature(
            FeatureStyle.ingatKu,
            actions: [
              if (syncing)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              else
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 28),
                  color: AppColors.primary,
                  onPressed: () => provider.fetchData(forceRefresh: true),
                  tooltip: 'Perbarui data',
                ),
              SizedBox(width: syncing ? 20 : 8),
            ],
          ),
          body: _buildBody(provider),
        );
      },
    );
  }

  Widget _buildBody(IngatkuProvider provider) {
    if (provider.isLoading && provider.semuaData.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.errorMessage != null && provider.semuaData.isEmpty) {
      return TemanMessage(
        mood: MaskotMood.cemas,
        title: 'Gambar belum bisa dimuat',
        body: provider.errorMessage,
        actionLabel: 'Coba lagi',
        onAction: () => provider.fetchData(forceRefresh: true),
      );
    }
    return RefreshIndicator(
      onRefresh: () => provider.fetchData(forceRefresh: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const Text(
            'Mau belajar atau main kuis?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 22,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          PopIn(
            child: _ModeCard(
              picture: 'belajar',
              title: 'Belajar',
              description: 'Kenali nama dan kegunaan benda di sekitarmu.',
              buttonText: 'Mulai belajar',
              color: FeatureStyle.simbolKu.color,
              onTap: () => _open(const IngatkuKategoriScreen()),
            ),
          ),
          const SizedBox(height: 20),
          PopIn(
            order: 2,
            child: _ModeCard(
              picture: 'latihan',
              title: 'Latihan',
              description: 'Lihat gambarnya, lalu pilih jawaban yang benar.',
              buttonText: 'Mulai latihan',
              color: FeatureStyle.ingatKu.color,
              onTap: () => _open(const IngatkuKuisScreen()),
            ),
          ),
        ],
      ),
    );
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class _ModeCard extends StatelessWidget {
  final String picture;
  final String title;
  final String description;
  final String buttonText;
  final Color color;
  final VoidCallback onTap;

  const _ModeCard({
    required this.picture,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: stickerBox(color: color, radius: 30, edge: edgeOf(color)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/images/fitur/$picture.png',
                height: 112,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 28,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onTap, child: Text(buttonText)),
        ],
      ),
    );
  }
}
