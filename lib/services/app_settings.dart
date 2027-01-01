import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan tampilan dan suara, tersimpan di HP ini.
class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const _themeKey = 'app_theme_mode';
  static const _soundKey = 'app_sound_effects';

  SharedPreferences? _prefs;
  ThemeMode _themeMode = ThemeMode.system;
  bool _soundEffects = true;

  /// Bawaannya mengikuti pengaturan HP.
  ThemeMode get themeMode => _themeMode;

  /// Bunyi kecil saat menekan dan bermain. Tidak memengaruhi suara yang
  /// membacakan kalimat, alarm, atau nada pengingat.
  bool get soundEffects => _soundEffects;

  void load(SharedPreferences prefs) {
    _prefs = prefs;
    // `get`, bukan `getString`: nilai dengan jenis lain tidak boleh membuat
    // aplikasi gagal dibuka.
    _themeMode = ThemeMode.values.asNameMap()[prefs.get(_themeKey)] ??
        ThemeMode.system;
    _soundEffects = prefs.get(_soundKey) != false;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    _prefs?.setString(_themeKey, mode.name);
  }

  void setSoundEffects(bool on) {
    _soundEffects = on;
    notifyListeners();
    _prefs?.setBool(_soundKey, on);
  }
}
