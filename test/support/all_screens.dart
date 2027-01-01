import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkusense/constants/app_theme.dart';
import 'package:inkusense/features/ingatku/domain/entities/ingatku_entity.dart';
import 'package:inkusense/features/ingatku/domain/repositories/ingatku_repository_interface.dart';
import 'package:inkusense/features/ingatku/presentation/providers/ingatku_provider.dart';
import 'package:inkusense/features/ingatku/presentation/screens/ingatku_belajar_screen.dart';
import 'package:inkusense/features/ingatku/presentation/screens/ingatku_dashboard_screen.dart';
import 'package:inkusense/features/ingatku/presentation/screens/ingatku_kategori_screen.dart';
import 'package:inkusense/features/ingatku/presentation/screens/ingatku_kuis_screen.dart';
import 'package:inkusense/features/ingatku/presentation/screens/result_screen.dart';
import 'package:inkusense/features/isyaratku/screens/isyaratku_screen.dart';
import 'package:inkusense/screens/akun_saya_screen.dart';
import 'package:inkusense/screens/alarm_ring_screen.dart';
import 'package:inkusense/screens/auth/login_screen.dart';
import 'package:inkusense/screens/auth/register_screen.dart';
import 'package:inkusense/screens/captionku_screen.dart';
import 'package:inkusense/screens/credits_screen.dart';
import 'package:inkusense/screens/edit_profil_screen.dart';
import 'package:inkusense/screens/ekspresiku_screen.dart';
import 'package:inkusense/screens/home_screen.dart';
import 'package:inkusense/screens/informasiku_screen.dart';
import 'package:inkusense/screens/jadwalku_screen.dart';
import 'package:inkusense/screens/keamanan_akun_screen.dart';
import 'package:inkusense/screens/kontak_pendamping_screen.dart';
import 'package:inkusense/screens/onboarding_screen.dart';
import 'package:inkusense/screens/pilih_anak_screen.dart';
import 'package:inkusense/screens/privacy_policy_screen.dart';
import 'package:inkusense/screens/splash_screen.dart';
import 'package:inkusense/screens/tentang_inkusense_screen.dart';
import 'package:inkusense/screens/welcome_profile_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'board_page.dart';
import 'fake_backend.dart';

/// Satu layar untuk dibuka tes: [page], lalu [then] untuk sampai ke keadaan
/// yang dimaksud, misalnya membuka tab.
class ScreenCase {
  final String name;
  final Widget page;
  final Future<void> Function(WidgetTester tester)? then;

  const ScreenCase(this.name, this.page, [this.then]);
}

Future<void> Function(WidgetTester) _tap(Finder finder) => (tester) async {
      await tester.ensureVisible(finder);
      await play(tester, seconds: 1);
      await tester.tap(finder);
      await play(tester);
    };

Future<void> Function(WidgetTester) _tapAll(List<Finder> finders) =>
    (tester) async {
      for (final finder in finders) {
        await _tap(finder)(tester);
      }
    };

final _items = [
  for (final (i, name) in ['Sapu', 'Penggorengan', 'Buku', 'Sabun'].indexed)
    IngatkuEntity(
      id: i,
      namaObjek: name,
      deskripsi: 'Dipakai untuk membantu pekerjaan di rumah setiap hari.',
      caraPenggunaan: 'Pegang gagangnya, lalu gerakkan pelan-pelan.',
      kategori: [
        'Peralatan Rumah',
        'Peralatan Dapur & Makan',
        'Peralatan Sekolah & Aksesoris',
        'Peralatan Kebersihan & Mandi',
      ][i],
      gambarUrl: '',
      pertanyaan: 'Benda apakah yang ada di gambar ini?',
      pilihanA: 'Sapu',
      pilihanB: 'Penggorengan',
      pilihanC: 'Buku tulis bergaris',
      pilihanD: 'Sabun',
      jawabanBenar: 'Sapu',
    ),
];

class _Items implements IngatkuRepositoryInterface {
  @override
  Future<List<IngatkuEntity>> getSemuaData({bool forceRefresh = false}) async =>
      _items;
}

/// Setiap layar aplikasi. SimbolKu punya tes tata letaknya sendiri.
final screenCases = [
  const ScreenCase('splash', SplashScreen()),
  const ScreenCase('perkenalan', OnboardingScreen()),
  ScreenCase(
    'perkenalan_2',
    const OnboardingScreen(),
    _tap(find.text('Lanjut')),
  ),
  ScreenCase(
    'perkenalan_3',
    const OnboardingScreen(),
    _tapAll([find.text('Lanjut'), find.text('Lanjut')]),
  ),
  const ScreenCase('masuk', LoginScreen()),
  const ScreenCase('daftar', RegisterScreen()),
  const ScreenCase('nama_anak', WelcomeProfileScreen()),
  const ScreenCase('profil_anak', PilihAnakScreen()),
  const ScreenCase('beranda', HomeScreen(nama: 'Budi')),
  ScreenCase(
    'riwayat',
    const HomeScreen(nama: 'Budi'),
    _tap(find.text('Riwayat')),
  ),
  ScreenCase(
    'bantuanku',
    const HomeScreen(nama: 'Budi'),
    _tap(find.text('BantuanKu')),
  ),
  ScreenCase(
    'profil',
    const HomeScreen(nama: 'Budi'),
    _tap(find.text('Profil')),
  ),
  const ScreenCase('isyaratku', IsyaratkuScreen()),
  const ScreenCase('captionku', CaptionkuScreen()),
  const ScreenCase('ekspresiku', EkspresikuScreen()),
  const ScreenCase('ingatku', IngatkuDashboardScreen()),
  const ScreenCase('ingatku_kategori', IngatkuKategoriScreen()),
  ScreenCase(
    'ingatku_belajar',
    IngatkuBelajarScreen(kategori: 'Peralatan Rumah', items: _items),
  ),
  const ScreenCase('kuis', IngatkuKuisScreen()),
  ScreenCase('kuis_benar', const IngatkuKuisScreen(), (tester) async {
    await tester.tap(find.text('Sapu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 250));
  }),
  ScreenCase(
    'kuis_salah',
    const IngatkuKuisScreen(),
    _tap(find.text('Sabun')),
  ),
  ScreenCase(
    'kuis_hasil',
    ResultScreen(score: 8, totalQuestions: 10, onPlayAgain: () {}),
  ),
  const ScreenCase('jadwalku', JadwalkuScreen()),
  ScreenCase(
    'jadwalku_hapus',
    const JadwalkuScreen(),
    _tap(find.text('Hapus jadwal')),
  ),
  ScreenCase(
    'jadwalku_hapus_semua',
    const JadwalkuScreen(),
    _tapAll([find.text('Hapus jadwal'), find.text('Semua jadwal')]),
  ),
  ScreenCase(
    'jadwalku_tambah',
    const JadwalkuScreen(),
    _tap(find.text('Tambah')),
  ),
  ScreenCase(
    'jadwalku_jam',
    const JadwalkuScreen(),
    _tapAll([find.text('Tambah'), find.byIcon(Icons.access_time_rounded)]),
  ),
  ScreenCase(
    'jadwalku_lima',
    const JadwalkuScreen(),
    _tapAll([find.text('Tambah'), find.text('Buat 5 jadwal sekaligus')]),
  ),
  ScreenCase(
    'jadwalku_nada',
    const JadwalkuScreen(),
    _tapAll([find.text('Tambah'), find.byIcon(Icons.music_note_outlined)]),
  ),
  const ScreenCase(
    'alarm',
    AlarmRingScreen(
      alarmId: 1,
      schedule: {
        'id': '1234567890',
        'title': 'Sikat gigi sebelum tidur',
        'ringtoneType': 'custom_voice',
      },
    ),
  ),
  ScreenCase(
    'informasiku',
    const InformasikuScreen(),
    _tap(find.text('IsyaratKu')),
  ),
  const ScreenCase('tentang', TentangInkusenseScreen()),
  const ScreenCase('privasi', PrivacyPolicyScreen()),
  const ScreenCase('kredit', CreditsScreen()),
  const ScreenCase('kontak', KontakPendampingScreen()),
  const ScreenCase('keamanan', KeamananAkunScreen()),
  const ScreenCase('informasi_pribadi', InformasiPribadiScreen()),
  const ScreenCase('edit_profil', EditProfilScreen()),
];

/// Anak aktif, riwayat, dan jadwal contoh.
Future<FakeBackend> startAllScreens() async {
  final server = await startBoardBackend();
  server
    ..addChild('c1', 'Budi')
    ..addChild('c2', 'Siti')
    ..events.addAll([
      eventRow('e1', 'c1', '2026-12-31T08:00:00Z', text: 'saya mau makan'),
      eventRow('e2', 'c1', '2026-12-31T07:00:00Z',
          kind: 'speech_caption',
          text: 'ayo kita berangkat ke sekolah sekarang'),
    ])
    ..quizzes.add(quizRow('q1', 'c1', '2026-12-30T07:00:00Z'));
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    'jadwalku_schedules',
    jsonEncode([
      for (final (i, title) in ['Sikat gigi', 'Berangkat ke sekolah'].indexed)
        {
          'id': '123456789$i',
          'title': title,
          'dateTime': DateTime(2026, 1, 1, 6 + i, 30).toIso8601String(),
          'repeatOption': 'Harian',
          'hiddenDates': <String>[],
          'ringtone': 'Hey There',
          'ringtoneType': 'asset',
        },
      {
        'id': '1234567899',
        'title': 'Minum obat',
        'dateTime': DateUtils.dateOnly(DateTime.now()).toIso8601String(),
        'repeatOption': 'Tidak',
        'hiddenDates': <String>[],
        'ringtone': 'Hey There',
        'ringtoneType': 'asset',
      },
    ]),
  );
  answerPlugins();
  return server;
}

/// Plugin suara dijawab [reply], atau kosong. Nama channel audioplayers berisi
/// id acak, jadi dikenali dari awalannya.
void answerPlugins({Object? Function(MethodCall call)? reply}) {
  const plugins = [
    'xyz.luan/audioplayers',
    'com.llfbandit.record/',
    'plugin.csdcorp.com/speech_to_text',
    'flutter_tts',
  ];
  const codec = StandardMethodCodec();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.allMessagesHandler = (channel, handler, message) {
    if (plugins.any(channel.startsWith)) {
      return Future.value(codec.encodeSuccessEnvelope(
        reply?.call(codec.decodeMethodCall(message)),
      ));
    }
    return handler != null
        ? handler(message)
        : messenger.delegate.send(channel, message);
  };
  addTearDown(() => messenger.allMessagesHandler = null);
}

/// Memutar animasi tanpa menunggunya berhenti; sebagian memang berulang.
Future<void> play(WidgetTester tester, {int seconds = 4}) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 4)),
    );
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> openScreen(
  WidgetTester tester,
  ScreenCase screen, {
  Size size = const Size(412, 915),
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  tester.view.padding = const FakeViewPadding(top: 48, bottom: 48);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final items = IngatkuProvider(repository: _Items());
  await items.fetchData();
  await tester.pumpWidget(ChangeNotifierProvider.value(
    value: items,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: temanTheme(brightness).copyWith(platform: TargetPlatform.android),
      home: screen.page,
    ),
  ));
  await play(tester);
  await screen.then?.call(tester);
}

/// Menutup layar supaya timer dan animasinya selesai.
Future<void> closeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}
