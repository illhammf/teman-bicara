import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/card_role_colors.dart';
import '../models/simbol_model.dart';
import '../utils/sentence_composer.dart';
import 'card_picture.dart';
import 'fit_label.dart';

/// Strip kalimat: pembuka (dihapus sekaligus lewat ×), kartu yang dipilih,
/// lalu tombol hapus terakhir dan kosongkan.
class SentenceStrip extends StatelessWidget {
  final SentenceComposer composer;
  final String? Function(BoardCard card) imageUrl;
  final VoidCallback onRemoveStarter;
  final VoidCallback onRemoveLast;
  final VoidCallback onClear;

  const SentenceStrip({
    super.key,
    required this.composer,
    required this.imageUrl,
    required this.onRemoveStarter,
    required this.onRemoveLast,
    required this.onClear,
  });

  static const double _pictureSize = 30;
  static const double _fontSize = 14;

  @override
  Widget build(BuildContext context) {
    final colors = CardRoleColors.of(context);
    // Strip selalu terlihat, jadi hurufnya dibatasi supaya di layar kecil
    // tetap ada ruang untuk kartu.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Builder(builder: (context) {
        final starter = composer.starter;
        final cards = composer.cards;
        return Container(
          height: _pictureSize + FitLabel.heightFor(context, _fontSize, 1) + 14,
          padding: const EdgeInsets.only(left: 4),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: context.colors.outline, width: 2),
          ),
          child: Row(
            children: [
              Expanded(
                child: starter.isEmpty && cards.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FitLabel(
                          'Pilih kartu',
                          fontSize: _fontSize,
                          fontWeight: FontWeight.w500,
                          color: context.colors.textPrimary,
                        ),
                      )
                    : Align(
                        alignment: Alignment.centerLeft,
                        // Kunci baru setiap isinya berubah: strip kembali ke
                        // ujung kanan, tempat kartu terbaru.
                        child: SingleChildScrollView(
                          key: ValueKey((starter.length, cards.length)),
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Row(
                            children: [
                              if (starter.isNotEmpty)
                                _starterGroup(context, starter, colors),
                              for (final card in cards)
                                _tile(context, card, colors),
                            ],
                          ),
                        ),
                      ),
              ),
              IconButton(
                onPressed: onRemoveLast,
                tooltip: 'Hapus kartu terakhir',
                icon: const Icon(Icons.backspace_outlined),
                color: context.colors.textPrimary,
              ),
              IconButton(
                onPressed: onClear,
                tooltip: 'Kosongkan',
                icon: const Icon(Icons.delete_outline),
                color: context.colors.textPrimary,
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _starterGroup(
    BuildContext context,
    List<BoardCard> starter,
    CardRoleColors colors,
  ) =>
      Container(
        margin: const EdgeInsets.fromLTRB(0, 3, 4, 3),
        decoration: BoxDecoration(
          color: context.colors.primarySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            for (final card in starter) _tile(context, card, colors),
            IconButton(
              onPressed: onRemoveStarter,
              tooltip: 'Hapus pembuka',
              icon: const Icon(Icons.close, size: 20),
              color: context.colors.textPrimary,
            ),
          ],
        ),
      );

  Widget _tile(BuildContext context, BoardCard card, CardRoleColors colors) =>
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        constraints: const BoxConstraints(minWidth: 40),
        decoration: BoxDecoration(
          color: colors.background(card.role),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CardPicture(
              card: card,
              imageUrl: imageUrl(card),
              size: _pictureSize,
            ),
            Text(
              card.label,
              maxLines: 1,
              style: FitLabel.styleOf(context, color: colors.label)
                  .copyWith(fontSize: _fontSize),
            ),
          ],
        ),
      );
}
