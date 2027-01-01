import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class JadwalService {
  static final JadwalService _instance = JadwalService._internal();
  factory JadwalService() => _instance;
  JadwalService._internal();

  static const String _key = 'jadwalku_schedules';

  Future<void> saveSchedules(List<Map<String, dynamic>> schedules) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Convert DateTime to String for JSON encoding
    final List<Map<String, dynamic>> serializableSchedules = schedules.map((s) {
      final newMap = Map<String, dynamic>.from(s);
      if (newMap['dateTime'] is DateTime) {
        newMap['dateTime'] = (newMap['dateTime'] as DateTime).toIso8601String();
      }
      return newMap;
    }).toList();

    await prefs.setString(_key, jsonEncode(serializableSchedules));
  }

  Future<List<Map<String, dynamic>>> loadSchedules() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_key);
    if (data == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(data);
      return decoded.map((e) {
        final map = Map<String, dynamic>.from(e);
        if (map['dateTime'] != null && map['dateTime'] is String) {
          map['dateTime'] = DateTime.parse(map['dateTime']);
        }
        return map;
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Membuang rekaman dan salinan musik milik [removed] yang tidak dipakai
  /// jadwal lain. Hanya berkas yang dibuat JadwalKu sendiri.
  Future<void> deleteUnusedSounds(List<Map<String, dynamic>> removed) async {
    final inUse = {for (final s in await loadSchedules()) s['customPath']};
    for (final path in {for (final s in removed) s['customPath']}) {
      if (path is! String || inUse.contains(path)) continue;
      if (!RegExp(r'/(custom_voice|musik)_\d+[^/]*$').hasMatch(path)) continue;
      try {
        final file = File(path);
        if (file.existsSync()) file.deleteSync();
      } catch (e) {
        debugPrint('Suara jadwal tidak bisa dibuang (${e.runtimeType}).');
      }
    }
  }
}

/// Apakah [schedule] ditandai selesai ("Hari ini saja") pada tanggal [date].
bool isHiddenOn(Map<String, dynamic> schedule, DateTime date) =>
    (schedule['hiddenDates'] as List<dynamic>? ?? const [])
        .contains(DateTime(date.year, date.month, date.day).toIso8601String());
