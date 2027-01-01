import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/sound_fx.dart';
import 'app_colors.dart';
import 'card_role_colors.dart';

/// Huruf tampilan Teman Bicara, dari `assets/fonts/` sehingga tidak perlu
/// internet.
const String appFontFamily = 'Nunito';

const _buttonRadius = BorderRadius.all(Radius.circular(20));

/// Bilah status dan navigasi HP di layar biasa.
SystemUiOverlayStyle systemBarsFor(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final icons = dark ? Brightness.light : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarBrightness: brightness,
    statusBarIconBrightness: icons,
    systemNavigationBarColor:
        (dark ? TemanColors.dark : TemanColors.light).surface,
    systemNavigationBarIconBrightness: icons,
  );
}

/// Bilah status dan navigasi HP di layar yang seluruhnya ungu.
const purpleSystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarBrightness: Brightness.dark,
  statusBarIconBrightness: Brightness.light,
  systemNavigationBarColor: AppColors.primary,
  systemNavigationBarIconBrightness: Brightness.light,
);

/// Tema seluruh aplikasi. Layar cukup memakai tombol, kotak isian, dan dialog
/// biasa; bentuk dan warnanya berasal dari sini.
ThemeData temanTheme([Brightness brightness = Brightness.light]) {
  final dark = brightness == Brightness.dark;
  final colors = dark ? TemanColors.dark : TemanColors.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: colors.primarySoft,
    onPrimaryContainer: colors.textPrimary,
    secondary: AppColors.accent,
    onSecondary: AppColors.ink,
    surface: colors.background,
    onSurface: colors.textPrimary,
    onSurfaceVariant: colors.textSecondary,
    error: colors.danger,
    outline: colors.outline,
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
    scaffoldBackgroundColor: colors.background,
    brightness: brightness,
    extensions: [CardRoleColors.light, colors],
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: colors.textPrimary,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor:
            dark ? const Color(0xFF3A3352) : const Color(0xFFDAD3E8),
        disabledForegroundColor: colors.textSecondary,
        elevation: 0,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        textStyle: label,
        shape: buttonShape,
        // Bunyinya dari SoundFx, bukan bunyi klik bawaan HP.
        enableFeedback: false,
      ).copyWith(
        elevation: const WidgetStatePropertyAll(0),
        backgroundBuilder: _chunkyButton,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.brand,
        side: BorderSide(color: colors.brand, width: 2),
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        textStyle: label,
        shape: buttonShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.brand,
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
      fillColor: colors.surface,
      hintStyle: TextStyle(color: colors.textSecondary),
      labelStyle: TextStyle(color: colors.textSecondary),
      prefixIconColor: colors.brand,
      suffixIconColor: colors.textSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: field(colors.outline, 1.5),
      enabledBorder: field(colors.outline, 1.5),
      disabledBorder: field(colors.line, 1.5),
      focusedBorder: field(colors.brand, 2.5),
      errorBorder: field(colors.danger, 1.5),
      focusedErrorBorder: field(colors.danger, 2.5),
      errorMaxLines: 3,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      titleTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: colors.textPrimary,
      ),
      contentTextStyle: TextStyle(
        fontFamily: appFontFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: colors.textSecondary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      // Gelap di kedua tema, supaya teks dan tombol putihnya terbaca.
      backgroundColor: dark ? const Color(0xFF4A3F6B) : AppColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: appFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.brand,
      linearTrackColor: colors.primarySoft,
    ),
    dividerTheme: DividerThemeData(color: colors.line, thickness: 1.5),
  );
}

Widget _chunkyButton(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) =>
    _ChunkyButton(
      pressed: states.contains(WidgetState.pressed),
      disabled: states.contains(WidgetState.disabled),
      child: child,
    );

/// Tombol dengan alas lebih gelap. Saat ditekan, alasnya hilang dan isinya
/// turun dengan bunyi kecil, seperti tombol mainan.
class _ChunkyButton extends StatefulWidget {
  final bool pressed;
  final bool disabled;
  final Widget? child;

  const _ChunkyButton({
    required this.pressed,
    required this.disabled,
    required this.child,
  });

  @override
  State<_ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<_ChunkyButton> {
  /// Posisi jari saat mulai menyentuh tombol.
  Offset? _down;

  /// Dihitung dari jari, bukan dari [_ChunkyButton.pressed]: ketukan yang
  /// sangat cepat selesai sebelum tombol sempat digambar tertekan.
  void _onPointerUp(PointerUpEvent event) {
    final down = _down;
    _down = null;
    if (widget.disabled || down == null) return;
    // Jari yang bergeser berarti menggulir layar.
    if ((event.position - down).distance < kTouchSlop) {
      SoundFx.play(Sfx.ketuk);
    }
  }

  @override
  Widget build(BuildContext context) {
    final flat = widget.pressed || widget.disabled;
    return Listener(
      onPointerDown: (event) => _down = event.position,
      onPointerUp: _onPointerUp,
      onPointerCancel: (_) => _down = null,
      // `ElevatedButton.icon` tidak memotong isinya mengikuti bentuk tombol.
      child: ClipRRect(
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
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
