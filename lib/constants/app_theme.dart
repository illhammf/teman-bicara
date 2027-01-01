import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'card_role_colors.dart';

/// Huruf tampilan Teman Bicara, dari `assets/fonts/` sehingga tidak perlu
/// internet.
const String appFontFamily = 'Nunito';

const _buttonRadius = BorderRadius.all(Radius.circular(20));

/// Tema seluruh aplikasi. Layar cukup memakai tombol, kotak isian, dan dialog
/// biasa; bentuk dan warnanya berasal dari sini.
ThemeData temanTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primarySoft,
    onPrimaryContainer: AppColors.textPrimary,
    secondary: AppColors.accent,
    onSecondary: AppColors.textPrimary,
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    error: AppColors.danger,
    outline: AppColors.outline,
  );
  const label = TextStyle(
    fontFamily: appFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w800,
  );
  const buttonShape = RoundedRectangleBorder(borderRadius: _buttonRadius);

  OutlineInputBorder field(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: appFontFamily,
    scaffoldBackgroundColor: AppColors.background,
    extensions: const [CardRoleColors.light],
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFDAD3E8),
        disabledForegroundColor: AppColors.textSecondary,
        elevation: 0,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        textStyle: label,
        shape: buttonShape,
      ).copyWith(
        elevation: const WidgetStatePropertyAll(0),
        backgroundBuilder: _chunkyButton,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary, width: 2),
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        textStyle: label,
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(48, 48),
        textStyle: label.copyWith(fontSize: 15),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 2,
      extendedTextStyle: label,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: const TextStyle(color: AppColors.textSecondary),
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      prefixIconColor: AppColors.primary,
      suffixIconColor: AppColors.textSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: field(AppColors.outline, 1.5),
      enabledBorder: field(AppColors.outline, 1.5),
      disabledBorder: field(AppColors.line, 1.5),
      focusedBorder: field(AppColors.primary, 2.5),
      errorBorder: field(AppColors.danger, 1.5),
      focusedErrorBorder: field(AppColors.danger, 2.5),
      errorMaxLines: 3,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: const TextStyle(
        fontFamily: appFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: const TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.primarySoft,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1.5),
  );
}

/// Tombol dengan alas lebih gelap. Saat ditekan, alasnya hilang dan isinya
/// turun, seperti tombol mainan.
Widget _chunkyButton(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) {
  final flat = states.contains(WidgetState.pressed) ||
      states.contains(WidgetState.disabled);
  // `ElevatedButton.icon` tidak memotong isinya mengikuti bentuk tombol.
  return ClipRRect(
    borderRadius: _buttonRadius,
    child: AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 90),
      foregroundDecoration: BoxDecoration(
        border: Border(
          bottom: flat
              ? BorderSide.none
              : const BorderSide(color: Color(0x382A2238), width: 5),
        ),
      ),
      child: Transform.translate(
        offset: Offset(0, flat ? 0 : -2),
        child: child,
      ),
    ),
  );
}
