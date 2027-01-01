import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../widgets/bouncy.dart';
import '../../../widgets/sticker_box.dart';
import '../../../widgets/teman_loading.dart';

class ActionButtonsRow extends StatelessWidget {
  final VoidCallback onBackspace;
  final VoidCallback onSpace;
  final VoidCallback onClearAll;
  /// `null` menonaktifkan tombol simpan (misalnya selama penyimpanan).
  final VoidCallback? onSaveHistory;
  final bool isSaving;

  const ActionButtonsRow({
    super.key,
    required this.onBackspace,
    required this.onSpace,
    required this.onClearAll,
    required this.onSaveHistory,
    this.isSaving = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildButton(
                context,
                icon: Icons.backspace_rounded,
                label: 'Hapus huruf',
                onTap: onBackspace,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildButton(
                context,
                icon: Icons.space_bar_rounded,
                label: 'Spasi',
                onTap: onSpace,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildButton(
                context,
                icon: Icons.cleaning_services_rounded,
                label: 'Bersihkan',
                onTap: onClearAll,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            key: const ValueKey('isyarat_save_button'),
            onPressed: onSaveHistory,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.ink,
            ),
            icon: isSaving
                ? const TemanDots(size: 7)
                : const Icon(Icons.bookmark_rounded, size: 22),
            label: Text(isSaving ? 'Menyimpan…' : 'Simpan ke Riwayat'),
          ),
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Bouncy(
      onTap: onTap,
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: stickerBox(context, color: context.colors.surface, radius: 18),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: context.colors.brand),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: context.colors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
