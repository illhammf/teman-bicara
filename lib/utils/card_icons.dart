import 'package:flutter/material.dart';

import '../models/simbol_model.dart';

/// Nama ikon yang dikenal aplikasi. `icon_name` di database harus salah satu
/// dari ini; nama lain jatuh ke [_iconNameByLabel].
const Map<String, IconData> _icons = {
  // Dipakai icon_name di seed.
  'help_outline': Icons.help_outline,
  'local_drink_outlined': Icons.local_drink_outlined,
  'local_hospital_outlined': Icons.local_hospital_outlined,
  'menu_book_outlined': Icons.menu_book_outlined,
  'mood_bad_outlined': Icons.mood_bad_outlined,
  'nights_stay_outlined': Icons.nights_stay_outlined,
  'restaurant_outlined': Icons.restaurant_outlined,
  'school_outlined': Icons.school_outlined,
  'sentiment_dissatisfied_outlined': Icons.sentiment_dissatisfied_outlined,
  'sentiment_satisfied_outlined': Icons.sentiment_satisfied_outlined,
  'toys_outlined': Icons.toys_outlined,
  'wb_sunny_outlined': Icons.wb_sunny_outlined,
  // Dipakai pemetaan per label.
  'airline_seat_recline_normal_outlined':
      Icons.airline_seat_recline_normal_outlined,
  'battery_1_bar_outlined': Icons.battery_1_bar_outlined,
  'brush_outlined': Icons.brush_outlined,
  'check_circle_outline': Icons.check_circle_outline,
  'checkroom_outlined': Icons.checkroom_outlined,
  'clean_hands_outlined': Icons.clean_hands_outlined,
  'dry_cleaning_outlined': Icons.dry_cleaning_outlined,
  'favorite_border': Icons.favorite_border,
  'home_outlined': Icons.home_outlined,
  'pan_tool_alt_outlined': Icons.pan_tool_alt_outlined,
  'people_outline': Icons.people_outline,
  'person_outlined': Icons.person_outlined,
  'psychology_alt_outlined': Icons.psychology_alt_outlined,
  'ramen_dining_outlined': Icons.ramen_dining_outlined,
  'self_improvement_outlined': Icons.self_improvement_outlined,
  'sentiment_neutral_outlined': Icons.sentiment_neutral_outlined,
  'sentiment_very_dissatisfied_outlined':
      Icons.sentiment_very_dissatisfied_outlined,
  'shower_outlined': Icons.shower_outlined,
  'volunteer_activism_outlined': Icons.volunteer_activism_outlined,
  'water_drop_outlined': Icons.water_drop_outlined,
  'wc_outlined': Icons.wc_outlined,
  'weekend_outlined': Icons.weekend_outlined,
};

/// Untuk kartu seed yang `icon_name`-nya masih kosong (`KNOWN_ISSUES.md` M-25).
const Map<String, String> _iconNameByLabel = {
  'toilet': 'wc_outlined',
  'mandi': 'shower_outlined',
  'lapar': 'ramen_dining_outlined',
  'pipis': 'water_drop_outlined',
  'bab': 'airline_seat_recline_normal_outlined',
  'cuci tangan': 'clean_hands_outlined',
  'sikat gigi': 'brush_outlined',
  'ganti baju': 'checkroom_outlined',
  'istirahat': 'weekend_outlined',
  'berpakaian': 'dry_cleaning_outlined',
  'pulang': 'home_outlined',
  'takut': 'sentiment_very_dissatisfied_outlined',
  'bingung': 'psychology_alt_outlined',
  'capek': 'battery_1_bar_outlined',
  'bosan': 'sentiment_neutral_outlined',
  'tenang': 'self_improvement_outlined',
  'selesai': 'check_circle_outline',
  'saya': 'person_outlined',
  'mau': 'pan_tool_alt_outlined',
  'merasa': 'favorite_border',
  'saya ingin ditemani': 'people_outline',
  'saya butuh istirahat': 'weekend_outlined',
  'tolong bantu saya': 'volunteer_activism_outlined',
};

/// Ikon kartu tanpa gambar: `icon_name`, lalu label, lalu ikon umum.
IconData cardIcon(BoardCard card) =>
    _icons[card.iconName] ??
    _icons[_iconNameByLabel[card.label.toLowerCase()]] ??
    Icons.category_outlined;
