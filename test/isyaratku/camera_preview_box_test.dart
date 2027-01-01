import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/features/isyaratku/widgets/camera_preview_box.dart';
import 'package:inkusense/widgets/teman_loading.dart';

/// Kotak kamera IsyaratKu: gambarnya tidak boleh gepeng.
void main() {
  Future<void> show(WidgetTester tester, Size screen, Widget child) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = screen;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(MaterialApp(
      theme: temanTheme(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ));
  }

  /// Kamera sedang (720x480), dipegang tegak.
  const portrait = 480 / 720;
  const picture = Key('gambar kamera');

  for (final screen in const [Size(412, 915), Size(360, 640), Size(450, 2000)]) {
    testWidgets('gambar selebar kotak dan tidak gepeng di $screen', (
      tester,
    ) async {
      await show(
        tester,
        screen,
        const CameraFrame(
          aspectRatio: portrait,
          child: ColoredBox(key: picture, color: Colors.green),
        ),
      );
      final frame = tester.getRect(find.byType(CameraFrame));
      final image = tester.getRect(find.byKey(picture));
      expect(image.width / image.height, closeTo(portrait, 0.001));
      expect(frame.width, screen.width);
      expect(image.width, frame.width);
      // Hanya tepi atas dan bawah yang terpotong, sama banyak.
      expect(image.center, frame.center);
      expect(image.height, greaterThanOrEqualTo(frame.height));
      expect(frame.height, lessThanOrEqualTo(screen.height * 0.6));
      expect(frame.height, greaterThan(frame.width * 0.9));
    });
  }

  /// Plugin kamera yang gagal dengan [code] setelah sepersepuluh detik.
  void cameraFails(WidgetTester tester, String code) {
    const channel = MethodChannel('plugins.flutter.io/camera');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      channel,
      (_) => Future.delayed(
        const Duration(milliseconds: 100),
        () => throw PlatformException(code: code),
      ),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  }

  testWidgets('kamera gagal: dijelaskan, dan Coba lagi mencoba lagi', (
    tester,
  ) async {
    cameraFails(tester, 'cameraInUse');
    await show(tester, const Size(412, 915), const CameraPreviewBox());
    expect(find.byType(TemanLoading), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Kamera belum menyala'), findsOneWidget);
    expect(find.textContaining('Tutup aplikasi lain'), findsOneWidget);
    expect(find.byType(TemanLoading), findsNothing);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(find.byType(TemanLoading), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Kamera belum menyala'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('izin kamera ditolak: diberi tahu cara mengizinkan', (
    tester,
  ) async {
    cameraFails(tester, 'CameraAccessDenied');
    await show(tester, const Size(412, 915), const CameraPreviewBox());
    await tester.pumpAndSettle();
    expect(find.textContaining('Izinkan Teman Bicara'), findsOneWidget);
  });

  testWidgets('aplikasi ditinggalkan lalu dibuka lagi: kamera dicoba lagi', (
    tester,
  ) async {
    cameraFails(tester, 'cameraInUse');
    await show(tester, const Size(412, 915), const CameraPreviewBox());
    await tester.pumpAndSettle();

    // Dialog izin hanya membuat aplikasi "inactive", jadi tidak memicu apa pun.
    void go(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);
    go(AppLifecycleState.inactive);
    go(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byType(TemanLoading), findsNothing);

    go(AppLifecycleState.inactive);
    go(AppLifecycleState.hidden);
    go(AppLifecycleState.paused);
    go(AppLifecycleState.hidden);
    go(AppLifecycleState.inactive);
    go(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.byType(TemanLoading), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
