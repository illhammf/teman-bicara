import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/screens/kontak_pendamping_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/all_screens.dart';
import '../support/fake_auth.dart';
import '../support/fake_backend.dart';

void main() {
  late FakeBackend server;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    server = FakeBackend();
    await startSupabase(server);
    await signInRegistered();
  });
  tearDown(stopSupabase);

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: temanTheme(), home: const KontakPendampingScreen()),
    );
    await play(tester, seconds: 1);
  }

  testWidgets('gagal memuat tidak disamakan dengan "belum ada kontak" (M-04)',
      (tester) async {
    server.contactsOffline = true;
    await open(tester);
    // SDK mengulang sendiri permintaan baca yang gagal (1 + 2 + 4 detik).
    await play(tester, seconds: 8);
    expect(find.text('Kontak belum bisa dimuat'), findsOneWidget);
    expect(find.text('Belum ada kontak pendamping'), findsNothing);
    // Pesan untuk orang tua, bukan isi error.
    expect(find.textContaining('Exception'), findsNothing);

    server.contactsOffline = false;
    await tester.tap(find.text('Coba lagi'));
    await play(tester, seconds: 1);
    expect(find.text('Belum ada kontak pendamping'), findsOneWidget);
    await closeScreen(tester);
  });

  testWidgets('gagal menyimpan: isian tetap ada dan pesannya jelas',
      (tester) async {
    await open(tester);
    server.contactsOffline = true;
    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
    await play(tester, seconds: 1);
    await tester.enterText(find.byType(TextFormField).at(0), 'Ibu Ani');
    await tester.enterText(find.byType(TextFormField).at(1), '0812');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Tambah'));
    await play(tester, seconds: 1);
    expect(find.text('Ibu Ani'), findsOneWidget);
    expect(find.textContaining('Kontak belum tersimpan'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
    await closeScreen(tester);
  });
}
