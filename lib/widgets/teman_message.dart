import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'pop_in.dart';

/// Ekspresi maskot di layar tanpa isi.
enum MaskotMood {
  /// Memang belum ada isinya.
  tidur,

  /// Ada yang gagal, misalnya server tidak tersambung.
  cemas,
}

/// Layar kosong atau gagal memuat: maskot, penjelasan, dan langkah berikutnya.
class TemanMessage extends StatelessWidget {
  final MaskotMood mood;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  const TemanMessage({
    super.key,
    required this.mood,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopIn(
              child: Image.asset(
                'assets/images/maskot/${mood.name}.png',
                height: 150,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  body!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
