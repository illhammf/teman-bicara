import 'dart:io';

import 'package:flutter/services.dart';

/// Memuat Roboto dan Material Icons dari SDK Flutter. Font bawaan test lebih
/// lebar dari font di HP, jadi tidak bisa dipakai untuk menguji tata letak.
Future<void> loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('$fonts/$name').readAsBytes());

  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(read('Roboto-$weight.ttf'));
  }
  await roboto.load();
  await (FontLoader('MaterialIcons')
        ..addFont(read('MaterialIcons-Regular.otf')))
      .load();
}

/// Memuat Nunito, huruf tampilan Teman Bicara, dari aset aplikasi.
Future<void> loadNunito() async {
  final nunito = FontLoader('Nunito');
  for (final weight in ['Regular', 'Bold', 'ExtraBold']) {
    nunito.addFont(File('assets/fonts/Nunito-$weight.ttf')
        .readAsBytes()
        .then(ByteData.sublistView));
  }
  await nunito.load();
}
