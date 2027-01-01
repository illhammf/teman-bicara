import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../widgets/bouncy.dart';
import '../../../widgets/sticker_box.dart';

class SuggestionChipsList extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onSuggestionTap;

  const SuggestionChipsList({
    super.key,
    required this.suggestions,
    required this.onSuggestionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: stickerBox(context, radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_rounded, size: 20, color: context.colors.brand),
              SizedBox(width: 8),
              Text(
                'Saran kata',
                style: TextStyle(
                  color: context.colors.brand,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          if (suggestions.isNotEmpty) const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...suggestions.map((word) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Bouncy(
                        onTap: () => onSuggestionTap(word),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: context.colors.primarySoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            word,
                            style: TextStyle(
                              color: context.colors.brand,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            suggestions.isEmpty
                ? 'Saran kata muncul setelah ada huruf yang terdeteksi.'
                : 'Ketuk satu kata untuk menambahkannya ke kalimat.',
            style: TextStyle(fontSize: 14, color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
