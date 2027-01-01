import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/main.dart';
import 'package:inkusense/pages/simbolku_page.dart';
import 'package:inkusense/services/backend_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    BackendStatus.isSupabaseAvailable = false;
    SharedPreferences.setMockInitialValues({});
  });

  /// Ukuran layar ponsel, supaya tata letak sama seperti di perangkat.
  void usePhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
  }

  /// Font bawaan test lebih lebar dari font asli, jadi overflow tata letak
  /// diabaikan di sini. Error lain tetap menggagalkan test.
  void expectNoCrash(WidgetTester tester) {
    final error = tester.takeException();
    expect(error?.toString() ?? 'overflowed', contains('overflowed'));
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('tanpa backend: splash sampai login, error ditampilkan jelas', (
    tester,
  ) async {
    usePhoneScreen(tester);

    await tester.pumpWidget(const InkuSenseApp());
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.text('Mulai sekarang'));

    for (var page = 0; page < 3; page++) {
      await tapAndSettle(tester, find.byIcon(Icons.arrow_forward).last);
    }

    await tester.enterText(find.byType(TextFormField).at(0), 'a@contoh.invalid');
    await tester.enterText(find.byType(TextFormField).at(1), 'sandi-uji');
    await tester.ensureVisible(find.text('Masuk'));
    await tapAndSettle(tester, find.text('Masuk'));

    expect(find.text('Login Gagal'), findsOneWidget);
    expect(
      find.textContaining('Layanan autentikasi belum tersedia'),
      findsOneWidget,
    );
    expectNoCrash(tester);
  });

  testWidgets('tanpa backend: halaman SimbolKu terbuka tanpa crash', (
    tester,
  ) async {
    usePhoneScreen(tester);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => switch (call.method) {
        'getVoices' => <Object>[],
        'isLanguageAvailable' => true,
        _ => 1,
      },
    );

    await tester.pumpWidget(const MaterialApp(home: SimbolkuPage()));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(
      find.text('Kartu belum bisa dimuat. Periksa koneksi internet.'),
      findsOneWidget,
    );
    expect(find.text('Coba lagi'), findsOneWidget);
    expectNoCrash(tester);
  });
}
