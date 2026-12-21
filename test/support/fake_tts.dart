import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('flutter_tts');

/// Perilaku mesin suara palsu saat menerima `speak`.
enum TtsMode {
  /// Mulai berbicara (`speak.onStart`).
  speaks,

  /// Gagal membuat suara (`speak.onError`).
  error,

  /// Perintah diterima, tetapi tidak pernah ada kabar.
  silent,

  /// Panggilan ke plugin melempar error.
  throws,
}

/// Mesin suara palsu di channel `flutter_tts`. Plugin Dart-nya asli.
class FakeTts {
  FakeTts(WidgetTester tester) : _messenger = tester.binding.defaultBinaryMessenger {
    _messenger.setMockMethodCallHandler(_channel, _handle);
    addTearDown(() => _messenger.setMockMethodCallHandler(_channel, null));
  }

  final TestDefaultBinaryMessenger _messenger;
  final calls = <MethodCall>[];

  TtsMode mode = TtsMode.speaks;
  bool languageAvailable = true;
  List<Map<String, String>> voices = [
    voice('id-id-lokal', 'id-ID'),
  ];

  /// Null = platform tidak mendukung `getEngines`.
  List<String>? engines = ['com.google.android.tts'];

  /// Teks yang benar-benar sampai ke mesin suara, berurutan.
  List<String> get spoken => [
        for (final call in calls)
          if (call.method == 'speak') call.arguments as String,
      ];

  Iterable<String> get methods => calls.map((c) => c.method);

  Object? argumentOf(String method) =>
      calls.lastWhere((c) => c.method == method).arguments;

  static Map<String, String> voice(
    String name,
    String locale, {
    bool network = false,
    String features = '',
  }) =>
      {
        'name': name,
        'locale': locale,
        'network_required': network ? '1' : '0',
        'features': features,
      };

  Future<void> send(String method, [Object? arguments]) =>
      _messenger.handlePlatformMessage(
        _channel.name,
        const StandardMethodCodec()
            .encodeMethodCall(MethodCall(method, arguments)),
        (_) {},
      );

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call);
    switch (call.method) {
      case 'getEngines':
        if (engines == null) throw MissingPluginException();
        return engines;
      case 'getVoices':
        return voices;
      case 'isLanguageAvailable':
        return languageAvailable;
      case 'setLanguage':
        return languageAvailable ? 1 : 0;
      case 'speak':
        switch (mode) {
          case TtsMode.speaks:
            send('speak.onStart', true);
          case TtsMode.error:
            send('speak.onError', 'Error from TextToSpeech (speak) - -4');
          case TtsMode.silent:
            break;
          case TtsMode.throws:
            throw PlatformException(code: 'TtsError');
        }
        return 1;
    }
    return 1;
  }
}
