import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../services/tutorial_isyarat_service.dart';
import '../../../widgets/riwayat_save_feedback.dart';

import '../providers/isyaratku_provider.dart';
import '../widgets/action_buttons_row.dart';
import '../widgets/camera_preview_box.dart';

import '../widgets/detected_letter_card.dart';
import '../widgets/isyarat_mode_toggle.dart';
import '../widgets/model_status_banner.dart';
import '../widgets/read_aloud_button.dart';
import '../widgets/sentence_builder_card.dart';
import '../widgets/suggestion_chips_list.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/feature_style.dart';
import '../../../widgets/teman_app_bar.dart';

class IsyaratkuScreen extends StatelessWidget {
  const IsyaratkuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => IsyaratKuProvider(),
      child: const _IsyaratkuScreenContent(),
    );
  }
}

class _IsyaratkuScreenContent extends StatelessWidget {
  const _IsyaratkuScreenContent();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<IsyaratKuProvider>();

    return Scaffold(
      appBar: TemanAppBar.feature(
        FeatureStyle.isyaratKu,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_rounded, size: 28),
            color: AppColors.primary,
            tooltip: 'Panduan gerakan',
            onPressed: () => _showTutorialDialog(context, provider.isSibi),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Toggle Mode (selalu tampil)
              IsyaratModeToggle(
                isSibi: provider.isSibi,
                onChanged: (val) {
                  provider.setMode(val);
                },
              ),
              const SizedBox(height: 16),

              // 2. Camera Preview (selalu tampil, selalu memproses landmark)
              Stack(
                children: [
                  CameraPreviewBox(
                    onLandmarksDetected: (landmarks) {
                      provider.processLandmarks(landmarks);
                    },
                  ),
                  Positioned(
                    top: 45,
                    right: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        ValueListenableBuilder<int>(
                          valueListenable: provider.inferenceTimeNotifier,
                          builder: (context, inferenceTime, child) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.speed, color: Colors.greenAccent, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$inferenceTime µs',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 4),
                        ValueListenableBuilder<int>(
                          valueListenable: provider.endToEndLatencyNotifier,
                          builder: (context, latency, child) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.timer_outlined, color: AppColors.accent, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    'E2E: $latency ms',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        ValueListenableBuilder<int>(
                          valueListenable: provider.fpsNotifier,
                          builder: (context, fps, child) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.videocam, color: Colors.greenAccent, size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$fps FPS',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Status model: tanpa ini huruf "-" tampak seperti hasil deteksi.
              ModelStatusBanner(
                status: provider.modelStatus,
                modeName: provider.modeName,
                message: provider.modelMessage,
                onRetry: provider.retryModel,
              ),
              const SizedBox(height: 16),

              // 3. Huruf Terdeteksi
              DetectedLetterCard(
                letter: provider.detectedLetter,
                confidence: provider.confidence,
              ),
              const SizedBox(height: 16),

              // 4. Saran Kata
              SuggestionChipsList(
                suggestions: provider.suggestions,
                onSuggestionTap: (word) {
                  provider.selectSuggestion(word);
                },
              ),
              const SizedBox(height: 16),

              // 5. Kalimat (Menggabungkan kata saat ini)
              SentenceBuilderCard(
                sentence: provider.sentence,
              ),
              const SizedBox(height: 16),

              // 6. Action Buttons Row
              ActionButtonsRow(
                onBackspace: () {
                  provider.removeLetter();
                },
                onSpace: () {
                  provider.addSpace();
                },
                onClearAll: () {
                  provider.clearAll();
                },
                isSaving: provider.isSaving,
                onSaveHistory: provider.isSaving
                    ? null
                    : () async {
                        if (provider.sentence.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kalimat masih kosong!'),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.warning,
                            ),
                          );
                          return;
                        }

                        final result = await provider.saveToHistory();
                        if (context.mounted) {
                          showRiwayatSaveResult(context, result);
                        }
                      },
              ),
              const SizedBox(height: 24),

              // 7. Read Aloud Button
              ReadAloudButton(
                onTap: () {
                  provider.speakSentence();
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _showTutorialDialog(BuildContext context, bool isSibi) async {
    final modeName = isSibi ? 'SIBI' : 'BISINDO';

    // Show Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator(color: Colors.white)),
    );

    // Fetch data
    final service = TutorialIsyaratService();
    final tutorials = await service.getTutorials(modeName);

    if (!context.mounted) return;
    Navigator.pop(context); // Close loading dialog

    String? imageUrl;
    if (tutorials.isNotEmpty && tutorials.first.imageUrl != null && tutorials.first.imageUrl!.isNotEmpty) {
      imageUrl = tutorials.first.imageUrl;
    }



    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Panduan Gerakan $modeName', 
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.textPrimary)),
        contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        content: SizedBox(
          width: double.maxFinite,
          height: MediaQuery.of(context).size.height * 0.6,
          child: InteractiveViewer(
            panEnabled: true,
            boundaryMargin: const EdgeInsets.all(20),
            minScale: 0.5,
            maxScale: 4.0,
            child: imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (context, url, error) => Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, size: 60, color: AppColors.outline),
                        const SizedBox(height: 16),
                        Text(
                          'Gagal memuat tutorial $modeName\ndari server.', 
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image_not_supported, size: 60, color: AppColors.outline),
                      const SizedBox(height: 16),
                      Text(
                        'Gambar tutorial $modeName\nbelum tersedia.', 
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}
