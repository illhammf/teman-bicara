import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/all_screens.dart';
import '../support/fake_auth.dart';
import '../support/roboto.dart';

/// Semua layar terbuka tanpa error dan tanpa isi yang meluber, di HP biasa,
/// HP kecil, dengan huruf sistem dua kali lebih besar, dan di mode gelap.
void main() {
  setUpAll(() async {
    await loadRoboto();
    await loadNunito();
  });
  setUp(startAllScreens);
  tearDown(stopSupabase);

  group('mode gelap', () {
    for (final screen in screenCases) {
      testWidgets(screen.name, (tester) async {
        final semantics = tester.ensureSemantics();
        await openScreen(tester, screen, brightness: Brightness.dark);
        expect(tester.takeException(), isNull);
        // Tulisan gelap di atas latar gelap mudah lolos dari mata.
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
        await closeScreen(tester);
      });
    }
  });

  for (final (label, size, scale) in [
    ('HP biasa', const Size(412, 915), 1.0),
    ('HP kecil', const Size(320, 568), 1.0),
    ('huruf 2x', const Size(360, 740), 2.0),
  ]) {
    group(label, () {
      for (final screen in screenCases) {
        testWidgets(screen.name, (tester) async {
          await openScreen(tester, screen, size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          if (screen.name == 'alarm') {
            // Alarm harus bisa dimatikan tanpa menggulir layar.
            final stop = tester.getRect(find.byType(ElevatedButton));
            expect(stop.bottom, lessThanOrEqualTo(size.height - 24));
            expect(find.text('Oke, siap!').hitTestable(), findsOneWidget);
          }
          await closeScreen(tester);
        });
      }
    });
  }
}
