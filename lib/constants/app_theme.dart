import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Huruf tampilan Teman Bicara, dari `assets/fonts/` sehingga tidak perlu
/// internet.
const String appFontFamily = 'Nunito';

/// Tema Teman Bicara di atas [base]. Baru dipakai SimbolKu; layar lain
/// menyusul di Tahap 2 (`docs/DESAIN_TEMAN_BICARA.md`).
ThemeData temanTheme(ThemeData base) => base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: base.textTheme.apply(fontFamily: appFontFamily),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: appFontFamily),
    );
