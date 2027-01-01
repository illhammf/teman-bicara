import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_colors.dart';
import 'package:inkusense/main.dart';
import 'package:inkusense/screens/splash_screen.dart';
import 'package:inkusense/services/app_settings.dart';
import 'package:inkusense/services/backend_status.dart';
import 'package:inkusense/widgets/display_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mode terang/gelap dan efek suara, beserta pengaturannya di Profil.
void main() {
  final settings = AppSettings.instance;

  Future<void> load(Map<String, Object> saved) async {
    SharedPreferences.setMockInitialValues(saved);
    settings.load(await SharedPreferences.getInstance());
  }

  tearDown(() => load({}));

  test('bawaan: mengikuti HP, efek suara menyala', () async {
    await load({});
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.soundEffects, isTrue);
  });

  test('pilihan masih ada setelah aplikasi dibuka lagi', () async {
    await load({});
    settings
      ..setThemeMode(ThemeMode.dark)
      ..setSoundEffects(false);
    settings.load(await SharedPreferences.getInstance());
    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.soundEffects, isFalse);
  });

  test('isi tersimpan yang rusak kembali ke bawaan', () async {
    await load({'app_theme_mode': 3, 'app_sound_effects': 'x'});
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.soundEffects, isTrue);
  });

  group('aplikasi', () {
    setUp(() {
      BackendStatus.isSupabaseAvailable = false;
      return load({});
    });

    TemanColors colors(WidgetTester tester) =>
        tester.element(find.byType(SplashScreen)).colors;

    testWidgets('ikut berganti saat tema HP berganti', (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(const InkuSenseApp());
      await tester.pumpAndSettle();
      expect(colors(tester), TemanColors.light);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(colors(tester).background, TemanColors.dark.background);
    });

    testWidgets('pilihan di aplikasi mengalahkan tema HP', (tester) async {
      await tester.pumpWidget(const InkuSenseApp());
      settings.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();
      expect(colors(tester).background, TemanColors.dark.background);

      settings.setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(colors(tester).background, TemanColors.light.background);
    });
  });

  testWidgets('pengaturan di Profil', (tester) async {
    await load({});
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: DisplaySettings()),
    ));
    void expectSelected(String label) {
      for (final name in ['Ikuti HP', 'Terang', 'Gelap']) {
        expect(
          tester.getSemantics(find.text(name)),
          isSemantics(isSelected: name == label, isButton: true),
          reason: name,
        );
      }
    }

    expectSelected('Ikuti HP');
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expectSelected('Gelap');
    expect(settings.themeMode, ThemeMode.dark);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(settings.soundEffects, isFalse);
    semantics.dispose();
  });
}
