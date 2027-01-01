import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/widgets/bouncy.dart';
import 'package:inkusense/widgets/confetti_burst.dart';
import 'package:inkusense/widgets/pop_in.dart';
import 'package:inkusense/widgets/teman_loading.dart';
import 'package:inkusense/widgets/teman_maskot.dart';
import 'package:inkusense/widgets/teman_message.dart';
import 'package:inkusense/widgets/teman_nav_bar.dart';
import 'package:inkusense/widgets/teman_progress_bar.dart';
import 'package:inkusense/widgets/user_avatar.dart';

/// Komponen gaya Teman Bicara dan animasinya (`docs/DESAIN_TEMAN_BICARA.md`).
void main() {
  Future<void> show(WidgetTester tester, Widget child, {bool still = false}) =>
      tester.pumpWidget(MaterialApp(
        theme: temanTheme(),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Scaffold(body: Center(child: child)),
        ),
      ));

  double opacityOf(WidgetTester tester, String text) => tester
      .widget<FadeTransition>(find
          .ancestor(of: find.text(text), matching: find.byType(FadeTransition))
          .first)
      .opacity
      .value;

  group('Bouncy', () {
    testWidgets('mengecil saat ditekan, lalu menjalankan ketukan', (
      tester,
    ) async {
      var taps = 0;
      await show(tester, Bouncy(onTap: () => taps++, child: const Text('A')));
      double scale() =>
          tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

      final touch = await tester.startGesture(tester.getCenter(find.text('A')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(scale(), lessThan(1));
      await touch.up();
      await tester.pumpAndSettle();
      expect(scale(), 1);
      expect(taps, 1);
    });

    testWidgets('tanpa onTap tidak bergerak', (tester) async {
      await show(tester, const Bouncy(onTap: null, child: Text('A')));
      await tester.press(find.text('A'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1,
      );
    });
  });

  group('TemanLoading', () {
    /// Posisi kedua balon dan ketiga titik, termasuk gesernya.
    List<Rect> parts(WidgetTester tester) => [
          for (final e in [
            ...find.byType(Image).evaluate(),
            ...find
                .descendant(
                  of: find.byType(TemanDots),
                  matching: find.byType(Container),
                )
                .evaluate(),
          ])
            tester.getRect(find.byWidget(e.widget)),
        ];

    testWidgets('balon dan titik melompat', (tester) async {
      await show(tester, const TemanLoading(label: 'Memuat kartu…'));
      await tester.pump(const Duration(milliseconds: 100));
      final before = parts(tester);
      expect(before, hasLength(5));
      await tester.pump(const Duration(milliseconds: 180));
      expect(parts(tester), isNot(before));
      expect(find.text('Memuat kartu…'), findsOneWidget);
    });

    testWidgets('diam bila animasi dimatikan', (tester) async {
      await show(tester, const TemanLoading(), still: true);
      await tester.pumpAndSettle();
      final before = parts(tester);
      await tester.pump(const Duration(milliseconds: 180));
      expect(parts(tester), before);
    });
  });

  testWidgets('foto akun Google yang gagal dimuat diganti ikon', (
    tester,
  ) async {
    await show(
      tester,
      const UserAvatar(asset: 'https://contoh.invalid/foto.png', size: 60),
    );
    expect(tester.widget<Image>(find.byType(Image)).image, isA<NetworkImage>());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.face_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('PopIn', () {
    testWidgets('muncul bergantian menurut urutan', (tester) async {
      await show(
        tester,
        const Column(children: [
          PopIn(child: Text('satu')),
          PopIn(order: 5, child: Text('enam')),
        ]),
      );
      await tester.pump(const Duration(milliseconds: 250));
      expect(opacityOf(tester, 'satu'), greaterThan(0.9));
      expect(opacityOf(tester, 'enam'), 0);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, 'enam'), 1);
    });

    testWidgets('langsung tampil bila animasi dimatikan di HP', (tester) async {
      await show(
        tester,
        const PopIn(order: 5, child: Text('enam')),
        still: true,
      );
      expect(opacityOf(tester, 'enam'), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('TemanMaskot', () {
    testWidgets('mengobrol sebentar lalu diam', (tester) async {
      await show(tester, const TemanMaskot(size: 100));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('terus mengobrol hanya selama talking', (tester) async {
      await show(tester, const TemanMaskot(size: 100, talking: true));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(tester.hasRunningAnimations, isTrue);
      await show(tester, const TemanMaskot(size: 100));
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('diam bila animasi dimatikan di HP', (tester) async {
      await show(
        tester,
        const TemanMaskot(size: 100, talking: true),
        still: true,
      );
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('ConfettiBurst berhenti sendiri dan tidak menghalangi ketukan', (
    tester,
  ) async {
    var taps = 0;
    await show(
      tester,
      Stack(children: [
        ElevatedButton(onPressed: () => taps++, child: const Text('Main lagi')),
        const Positioned.fill(child: ConfettiBurst()),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Main lagi'));
    expect(taps, 1);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('TemanProgressBar bergerak ke nilai barunya', (tester) async {
    double shown() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    await show(tester, const TemanProgressBar(value: 0.2));
    await tester.pumpAndSettle();
    await show(tester, const TemanProgressBar(value: 0.8));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(), inExclusiveRange(0.2, 0.8));
    await tester.pumpAndSettle();
    expect(shown(), 0.8);
  });

  testWidgets('TemanMessage menawarkan langkah berikutnya', (tester) async {
    var retries = 0;
    await show(
      tester,
      TemanMessage(
        mood: MaskotMood.cemas,
        title: 'Gagal',
        actionLabel: 'Coba lagi',
        onAction: () => retries++,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Coba lagi'));
    expect(retries, 1);
  });

  testWidgets('TemanNavBar memberi tahu tab yang dipilih', (tester) async {
    final semantics = tester.ensureSemantics();
    int? picked;
    await show(tester, TemanNavBar(index: 0, onTap: (i) => picked = i));
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(picked, 3);
    expect(
      tester.getSemantics(find.text('Beranda')),
      isSemantics(isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Profil')),
      isSemantics(isSelected: false),
    );
    semantics.dispose();
  });
}
