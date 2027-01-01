import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/features/ingatku/domain/entities/ingatku_entity.dart';
import 'package:inkusense/features/ingatku/domain/repositories/ingatku_repository_interface.dart';
import 'package:inkusense/features/ingatku/presentation/providers/ingatku_provider.dart';
import 'package:inkusense/features/ingatku/presentation/screens/ingatku_dashboard_screen.dart';
import 'package:inkusense/features/ingatku/presentation/screens/ingatku_kuis_screen.dart';
import 'package:inkusense/features/ingatku/presentation/screens/result_screen.dart';
import 'package:inkusense/features/ingatku/presentation/widgets/option_button.dart';
import 'package:inkusense/services/sound_fx.dart';
import 'package:provider/provider.dart';

import '../support/roboto.dart';

class _Repository implements IngatkuRepositoryInterface {
  static const names = ['Sapu', 'Piring', 'Buku', 'Sabun'];

  @override
  Future<List<IngatkuEntity>> getSemuaData({bool forceRefresh = false}) async =>
      [
        for (final (i, name) in names.indexed)
          IngatkuEntity(
            id: i,
            namaObjek: name,
            deskripsi: 'Kegunaan $name',
            kategori: 'Peralatan Rumah',
            gambarUrl: '',
            pertanyaan: 'Benda apa ini? ($name)',
            pilihanA: names[0],
            pilihanB: names[1],
            pilihanC: names[2],
            pilihanD: names[3],
            jawabanBenar: name,
          ),
      ];
}

Future<void> _openQuiz(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final provider = IngatkuProvider(repository: _Repository());
  await provider.fetchData();
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: provider,
    child: const MaterialApp(home: IngatkuDashboardScreen()),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Mulai latihan'));
  await tester.pumpAndSettle();
}

/// Nama benda yang benar, dari pertanyaan yang sedang tampil.
String _answer(WidgetTester tester) {
  final question =
      tester.widget<Text>(find.textContaining('Benda apa ini?')).data!;
  return RegExp(r'\((\w+)\)').firstMatch(question)![1]!;
}

/// Menunggu maskot selesai bersorak.
Future<void> _nextQuestion(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1400));
  await tester.pumpAndSettle();
}

Future<void> _finish(WidgetTester tester) async {
  while (find.byType(ResultScreen).evaluate().isEmpty) {
    await tester.tap(find.widgetWithText(ElevatedButton, _answer(tester)));
    await _nextQuestion(tester);
  }
}

void main() {
  setUpAll(loadNunito);

  testWidgets('semua jawaban benar: skor 100', (tester) async {
    await _openQuiz(tester);
    await _finish(tester);
    expect(find.text('100'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kata di tombol jawaban tidak patah di HP kecil', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(
      theme: temanTheme(),
      home: Center(
        child: SizedBox(
          width: 133,
          height: 82,
          child: OptionButton(
            text: 'Penggorengan',
            color: Colors.white,
            onTap: () {},
          ),
        ),
      ),
    ));
    final text =
        tester.renderObject<RenderParagraph>(find.text('Penggorengan'));
    final boxes = text.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: 12),
    );
    expect(boxes.map((b) => b.top.round()).toSet(), hasLength(1));
  });

  testWidgets('"Main lagi" memulai kuis baru', (tester) async {
    await _openQuiz(tester);
    await _finish(tester);
    await tester.tap(find.text('Main lagi'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(IngatkuKuisScreen), findsOneWidget);
    expect(find.textContaining('Benda apa ini?'), findsOneWidget);

    await _finish(tester);
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('ketukan ganda pada jawaban benar hanya dihitung sekali', (
    tester,
  ) async {
    await _openQuiz(tester);
    final button = find.widgetWithText(ElevatedButton, _answer(tester));
    await tester.tap(button);
    await tester.tap(button, warnIfMissed: false);
    await _nextQuestion(tester);
    await _finish(tester);
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('jawaban salah menampilkan semangat, lalu lanjut', (
    tester,
  ) async {
    final played = <Sfx>[];
    SoundFx.recorder = played.add;
    addTearDown(() => SoundFx.recorder = null);
    await _openQuiz(tester);
    played.clear();
    final wrong = _Repository.names.firstWhere((n) => n != _answer(tester));
    await tester.tap(find.widgetWithText(ElevatedButton, wrong));
    await tester.pumpAndSettle();
    expect(played, contains(Sfx.salah));
    expect(played, isNot(contains(Sfx.benar)));
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    await _finish(tester);
    expect(find.text('75'), findsOneWidget);
    expect(played.where((s) => s == Sfx.benar), hasLength(3));
    expect(played.where((s) => s == Sfx.hore), hasLength(1));
  });
}
