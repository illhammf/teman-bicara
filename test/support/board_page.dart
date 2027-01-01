import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/models/child_profile.dart';
import 'package:inkusense/models/simbol_model.dart';
import 'package:inkusense/pages/simbolku_page.dart';
import 'package:inkusense/services/active_child_store.dart';
import 'package:inkusense/widgets/category_chip.dart';
import 'package:inkusense/widgets/sentence_strip.dart';
import 'package:inkusense/widgets/simbol_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_auth.dart';
import 'fake_backend.dart';
import 'fake_tts.dart';
import 'seed_board.dart';

/// Server palsu berisi seed, akun terdaftar `u1`, dan anak aktif "Budi".
Future<FakeBackend> startBoardBackend() async {
  SharedPreferences.setMockInitialValues({});
  final server = FakeBackend()..boardRows = seedRows();
  await startSupabase(server);
  await signInRegistered();
  await const ActiveChildStore()
      .set('u1', const ChildProfile(id: 'c1', displayName: 'Budi'));
  return server;
}

/// Membuka SimbolKu di layar berukuran [size] dp, termasuk bilah status dan
/// navigasi HP masing-masing 24 dp.
Future<FakeTts> openBoard(
  WidgetTester tester, {
  Size size = const Size(412, 915),
  double textScale = 1,
  bool loading = false,
}) async {
  final tts = FakeTts(tester);
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.view.padding = const FakeViewPadding(top: 48, bottom: 48);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(MaterialApp(
    theme: temanTheme().copyWith(platform: TargetPlatform.android),
    home: const SimbolkuPage(),
  ));
  if (!loading) {
    await settle(tester);
    return tts;
  }
  // Indikator memuat berputar terus, jadi tidak pernah "selesai".
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  return tts;
}

/// Kartu kata di grid (ungkapan cepat tidak termasuk).
final wordCards = find.byWidgetPredicate(
  (w) => w is SimbolCard && w.card.type == CardType.word,
  description: 'kartu kata',
);

Finder card(String label) => find.byWidgetPredicate(
      (w) => w is SimbolCard && w.card.label == label,
      description: 'kartu "$label"',
    );

Finder tab(String name) => find.widgetWithText(CategoryChip, name);

List<String> gridLabels(WidgetTester tester) => [
      for (final card in tester.widgetList<SimbolCard>(wordCards))
        card.card.label,
    ];

List<String> stripTexts(WidgetTester tester) => [
      for (final text in tester.widgetList<Text>(find.descendant(
        of: find.byType(SentenceStrip),
        matching: find.byType(Text),
      )))
        text.data!,
    ];

/// Seperti `tapAndSettle`, tetapi tidak menggulir bila sasarannya sudah
/// terlihat, sama seperti jari pengguna.
Future<void> tapBoard(WidgetTester tester, Finder finder) async {
  if (finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await settle(tester);
}
