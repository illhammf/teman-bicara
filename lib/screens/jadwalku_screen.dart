import 'dart:async';
import 'package:alarm/alarm.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/jadwal_service.dart';
import '../services/jadwal_alarm.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../widgets/bouncy.dart';
import '../widgets/pop_in.dart';
import '../widgets/sticker_box.dart';
import '../widgets/teman_app_bar.dart';
import '../widgets/teman_message.dart';

class JadwalkuScreen extends StatefulWidget {
  const JadwalkuScreen({super.key});

  @override
  State<JadwalkuScreen> createState() => _JadwalkuScreenState();
}

class _JadwalkuScreenState extends State<JadwalkuScreen> {
  // Data Kalender (Rentang hari yang bisa di-scroll: 7 hari ke belakang, 30 hari ke depan)
  late List<DateTime> _weekDays;
  DateTime _selectedDate = DateTime.now();

  // State untuk Tab
  bool _isJadwalTab = true; // true = Jadwal, false = Tambah

  // Data Jadwal
  List<Map<String, dynamic>> _schedules = [];

  // Form Controllers & State
  final TextEditingController _titleController = TextEditingController();
  DateTime _formDate = DateTime.now();
  TimeOfDay _formTime = TimeOfDay.now();

  // Fitur Baru
  String _repeatOption = 'Tidak'; // 'Tidak', 'Harian', 'Mingguan'
  // Nada dering yang dipilih (null = belum dipilih)
  Map<String, dynamic>? _selectedRingtoneMap;

  // Musik kustom dari file user
  final List<Map<String, dynamic>> _customRingtones = [];

  // Nada dering dari aset aplikasi
  final List<Map<String, dynamic>> _assetRingtones = [];

  // Audio Player
  final AudioPlayer _audioPlayer = AudioPlayer();
  AudioPlayer? _previewPlayer;
  Timer? _previewTimer;
  // Notifier, karena lembar pilihan nada tidak ikut dibangun ulang oleh
  // setState layar ini.
  final ValueNotifier<String?> _previewing = ValueNotifier(null);

  // Audio Recorder for Custom Voice
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  String? _recordedVoicePath;
  bool _isPlayingRecordedVoice = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlayingRecordedVoice = false);
    });
    // Membuat list tanggal mulai dari 3 hari lalu hingga 30 hari ke depan
    _weekDays = List.generate(
      34,
      (index) => DateTime.now().add(Duration(days: index - 3)),
    );
    _loadAssetRingtones();
    _loadSavedSchedules();
  }

  Future<void> _loadSavedSchedules() async {
    final savedSchedules = await JadwalService().loadSchedules();
    if (mounted) {
      setState(() {
        _schedules = savedSchedules;
      });
    }
  }

  void _loadAssetRingtones() {
    setState(() {
      _assetRingtones.addAll([
        {
          'name': 'Happy Kids Background Music',
          'type': 'asset',
          'path': 'audio/bombinsound-happy-kids-background-music-09-second-499549 (1).mp3',
          'icon': Icons.child_care,
        },
        {
          'name': 'Hey There',
          'type': 'asset',
          'path': 'audio/freesound_community-hey-there-63200.mp3',
          'icon': Icons.notifications_active,
        },
        {
          'name': 'Kids Music',
          'type': 'asset',
          'path': 'audio/oceanframemusic-kids-music-477216.mp3',
          'icon': Icons.music_note,
        },
        {
          'name': 'Oldfashioned Alarm',
          'type': 'asset',
          'path': 'audio/freesound_community-oldfashioned-alarm-34214.mp3',
          'icon': Icons.access_alarm,
        },
        {
          'name': 'Ringtone',
          'type': 'asset',
          'path': 'audio/freesound_community-ringtone-89218.mp3',
          'icon': Icons.phone_android,
        },
      ]);
    });
  }

  void _showMicrophoneDeniedDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mikrofon belum diizinkan'),
        content: const Text(
          'Untuk merekam suara, izinkan mikrofon di pengaturan HP, lalu coba '
          'lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Nanti saja'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Buka pengaturan'),
          ),
        ],
      ),
    );
  }

  // --- RECORDING METHODS ---
  Future<void> _toggleRecording() async {
    try {
      if (_isRecording) {
        final path = await _audioRecorder.stop();
        if (!mounted) return;
        setState(() {
          _isRecording = false;
          _recordedVoicePath = path;
          // Otomatis batal pilih nada dering biasa jika pakai suara kustom
          _selectedRingtoneMap = null;
        });
      } else {
        if (await _audioRecorder.hasPermission()) {
          final directory = await getApplicationDocumentsDirectory();
          final path =
              '${directory.path}/custom_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

          await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc),
            path: path,
          );
          if (!mounted) return;

          setState(() {
            _isRecording = true;
          });
        } else if (mounted) {
          _showMicrophoneDeniedDialog();
        }
      }
    } catch (e) {
      debugPrint('Error toggle recording: $e');
    }
  }

  Future<void> _playRecordedVoice() async {
    if (_recordedVoicePath == null) return;
    if (_isPlayingRecordedVoice) {
      await _audioPlayer.stop();
      if (mounted) setState(() => _isPlayingRecordedVoice = false);
    } else {
      setState(() => _isPlayingRecordedVoice = true);
      await _audioPlayer.play(DeviceFileSource(_recordedVoicePath!));
    }
  }

  void _deleteRecordedVoice() {
    if (_recordedVoicePath != null) {
      _audioPlayer.stop();
      final file = File(_recordedVoicePath!);
      if (file.existsSync()) file.deleteSync();
      setState(() {
        _recordedVoicePath = null;
        _isPlayingRecordedVoice = false;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _audioPlayer.dispose();
    _audioRecorder.dispose();
    _previewTimer?.cancel();
    _previewPlayer?.dispose();
    _previewing.dispose();
    super.dispose();
  }

  void _stopPreview() {
    _previewTimer?.cancel();
    _previewPlayer?.dispose();
    _previewPlayer = null;
    if (mounted) _previewing.value = null;
  }

  Future<void> _previewRingtone(Map<String, dynamic> r) async {
    _stopPreview();
    final path = r['path'] as String;
    final player = _previewPlayer = AudioPlayer();
    // Nada lain mungkin sudah diputar saat kabar dari pemutar ini datang.
    void stopThis() {
      if (identical(player, _previewPlayer)) _stopPreview();
    }

    _previewing.value = r['name'] as String;
    player.onPlayerComplete.listen((_) => stopThis());
    if (r['type'] == 'asset') {
      _previewTimer = Timer(const Duration(seconds: 5), stopThis);
    }
    try {
      await player.play(
        r['type'] == 'asset' ? AssetSource(path) : DeviceFileSource(path),
      );
    } catch (e) {
      debugPrint('Preview error: $e');
      stopThis();
    }
  }

  // Memilih musik kustom dari penyimpanan HP. Pemilih berkas Android sudah
  // memberi izin untuk berkas yang dipilih, jadi tidak perlu izin penyimpanan.
  Future<bool> _pickCustomMusic() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.audio);
      final file = result?.files.firstOrNull;
      if (file?.path == null || !mounted) return false;

      final exists = _customRingtones.any((r) => r['path'] == file!.path);
      final newEntry = {
        'name': '🎵 ${file!.name}',
        'type': 'custom',
        'path': file.path,
        'icon': Icons.library_music,
      };
      setState(() {
        if (!exists) _customRingtones.add(newEntry);
        _selectedRingtoneMap = newEntry;
      });
      _showMessage('Musik "${file.name}" dipilih sebagai nada dering!');
      return true;
    } catch (e) {
      debugPrint('Gagal memilih musik (${e.runtimeType}).');
      if (mounted) {
        _showMessage(
          'Musik belum bisa dipilih. Coba berkas lain.',
          color: AppColors.warning,
        );
      }
      return false;
    }
  }

  /// Menyalin musik pilihan ke penyimpanan aplikasi. Pemilih berkas menaruhnya
  /// di cache, yang boleh dihapus Android kapan saja, dan alarm menjadi bisu.
  Future<String?> _keepMusic(Map<String, dynamic>? ringtone) async {
    final path = ringtone?['path'] as String?;
    if (path == null || ringtone!['type'] != 'custom') return path;
    try {
      final folder = await getApplicationDocumentsDirectory();
      final name = path.split('/').last;
      final copy = await File(path).copy(
        '${folder.path}/musik_${DateTime.now().millisecondsSinceEpoch}_$name',
      );
      return copy.path;
    } catch (e) {
      debugPrint('Musik tidak bisa disalin (${e.runtimeType}).');
      return path;
    }
  }

  // Method buka picker nada dering dalam BottomSheet
  Future<void> _showRingtonePicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _RingtonePickerSheet(
        assetRingtones: _assetRingtones,
        customRingtones: _customRingtones,
        selectedMap: _selectedRingtoneMap,
        previewing: _previewing,
        onPreview: _previewRingtone,
        onStopPreview: _stopPreview,
        onPickCustomMusic: () async {
          if (await _pickCustomMusic() && ctx.mounted) Navigator.pop(ctx);
        },
        onSelect: (r) {
          setState(() => _selectedRingtoneMap = r);
          Navigator.pop(ctx);
        },
      ),
    );
    _stopPreview();
  }



  void _showMessage(String text, {Color color = AppColors.primary}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: color),
    );
  }

  /// Tamu belum bisa menyimpan jadwal. True bila sudah ditolak.
  bool _refuseGuest() {
    final isGuest = SupabaseService().currentUser?.isAnonymous ?? false;
    if (isGuest) {
      _showMessage(
        'Tamu tidak dapat menyimpan jadwal. Silakan daftar/login.',
        color: AppColors.warning,
      );
    }
    return isGuest;
  }

  void _saveSchedule() {
    if (_refuseGuest()) return;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showMessage(
        'Nama kegiatan tidak boleh kosong!',
        color: AppColors.warning,
      );
      return;
    }
    _addSchedules([(title: title, time: _formTime)]);
  }

  /// Menyimpan [items] dengan tanggal, pengulangan, dan nada dari formulir.
  Future<void> _addSchedules(
    List<({String title, TimeOfDay time})> items,
  ) async {
    if (_isSaving) return;
    _isSaving = true;
    // Rekaman yang masih berjalan ikut dipakai, bukan hilang.
    if (_isRecording) await _toggleRecording();

    final ringtone = _selectedRingtoneMap;
    final voice = _recordedVoicePath;
    final sound = voice ?? await _keepMusic(ringtone);
    _isSaving = false;
    if (!mounted) return;

    final now = DateTime.now();
    final added = [
      for (final (i, item) in items.indexed)
        <String, dynamic>{
          'id': '${now.millisecondsSinceEpoch}_$i',
          'title': item.title,
          'dateTime': _startTime(item.time, now),
          'repeatOption': _repeatOption,
          'hiddenDates': <String>[],
          'ringtone': voice != null
              ? 'Instruksi Suara (Kustom)'
              : (ringtone?['name'] ?? 'Default'),
          'ringtoneType': voice != null
              ? 'custom_voice'
              : (ringtone?['type'] ?? 'system_ringtone'),
          'customPath': sound,
        },
    ];
    final missed = _repeatOption == 'Tidak'
        ? added.where((s) => !(s['dateTime'] as DateTime).isAfter(now)).length
        : 0;

    setState(() {
      _schedules.addAll(added);
      // Pindahkan pilihan kalender ke tanggal yang baru saja ditambahkan
      _selectedDate = DateUtils.dateOnly(_formDate);
      _isJadwalTab = true;
      _resetForm();
    });
    final alarmsSet = await _storeSchedules();
    if (!mounted) return;

    if (!alarmsSet) {
      _showMessage(
        'Jadwal tersimpan, tetapi alarmnya gagal dipasang. Tutup lalu buka '
        'lagi Teman Bicara.',
        color: AppColors.warning,
      );
    } else if (missed > 0) {
      _showMessage(
        added.length == 1
            ? 'Jadwal tersimpan, tetapi jamnya sudah lewat, jadi alarmnya '
                'tidak berbunyi.'
            : '${added.length} jadwal tersimpan. $missed jamnya sudah lewat, '
                'jadi alarmnya tidak berbunyi.',
        color: AppColors.warning,
      );
    } else {
      _showMessage(
        added.length == 1
            ? 'Jadwal berhasil ditambahkan!'
            : '${added.length} jadwal berhasil ditambahkan!',
      );
    }
  }

  /// Menit yang sedang berjalan dianggap "sebentar lagi", misalnya saat
  /// mencoba alarm.
  DateTime _startTime(TimeOfDay time, DateTime now) {
    final chosen = DateTime(
      _formDate.year,
      _formDate.month,
      _formDate.day,
      time.hour,
      time.minute,
    );
    final isThisMinute =
        !chosen.isAfter(now) && now.difference(chosen).inMinutes < 1;
    return isThisMinute ? now.add(const Duration(seconds: 10)) : chosen;
  }

  void _resetForm() {
    _titleController.clear();
    _formDate = DateTime.now();
    _formTime = TimeOfDay.now();
    _repeatOption = 'Tidak';
    _selectedRingtoneMap = null;
    _recordedVoicePath = null;
  }

  /// Menyimpan jadwal, lalu menyamakan alarm di HP. False bila ada alarm yang
  /// gagal dipasang.
  Future<bool> _storeSchedules() async {
    await JadwalService().saveSchedules(_schedules);
    return JadwalAlarm.sync();
  }

  /// Menghapus [removed] beserta alarmnya. Bisa diurungkan selama pesannya
  /// masih tampil; setelah itu rekaman dan musiknya ikut dibuang.
  void _deleteSchedules(List<Map<String, dynamic>> removed) {
    final ids = {for (final s in removed) s['id']};
    setState(() => _schedules.removeWhere((s) => ids.contains(s['id'])));
    _storeSchedules();

    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger
        .showSnackBar(SnackBar(
          content: Text(
            removed.length == 1
                ? 'Jadwal dihapus'
                : '${removed.length} jadwal dihapus',
          ),
          duration: const Duration(seconds: 5),
          persist: false,
          action: SnackBarAction(
            label: 'Urungkan',
            textColor: AppColors.accent,
            onPressed: () => _restoreSchedules(removed),
          ),
        ))
        .closed
        .then((reason) {
      if (reason != SnackBarClosedReason.action) {
        JadwalService().deleteUnusedSounds(removed);
      }
    });
  }

  Future<void> _restoreSchedules(List<Map<String, dynamic>> removed) async {
    if (mounted) {
      setState(() => _schedules.addAll(removed));
      await _storeSchedules();
      return;
    }
    // Pesannya masih tampil setelah layar ini ditutup.
    final service = JadwalService();
    await service.saveSchedules([...await service.loadSchedules(), ...removed]);
    await JadwalAlarm.sync();
  }

  /// Jadwal sekali jalan yang jamnya sudah lewat. Yang berulang tidak pernah
  /// selesai.
  static bool _isPassed(Map<String, dynamic> schedule) =>
      (schedule['repeatOption'] ?? 'Tidak') == 'Tidak' &&
      !(schedule['dateTime'] as DateTime).isAfter(DateTime.now());

  /// Menghapus satu jadwal. Yang berulang ditanya dulu.
  Future<void> _askDelete(Map<String, dynamic> schedule) async {
    if ((schedule['repeatOption'] ?? 'Tidak') == 'Tidak') {
      _deleteSchedules([schedule]);
      return;
    }
    final onlyToday = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kegiatan berulang'),
        content: const Text(
            'Tandai selesai untuk hari ini saja, atau hapus semua pengulangannya?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hari ini saja'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hapus semua'),
          ),
        ],
      ),
    );
    if (onlyToday == null || !mounted) return;
    onlyToday ? _finishForSelectedDate(schedule) : _deleteSchedules([schedule]);
  }

  Future<void> _showDeleteMenu() async {
    final passed = _schedules.where(_isPassed).toList();
    final all = [..._schedules];
    final chosen = await showModalBottomSheet<List<Map<String, dynamic>>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(
                'Hapus yang mana?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: context.colors.textPrimary,
                ),
              ),
              _DeleteChoice(
                icon: Icons.history_rounded,
                title: 'Yang sudah lewat',
                body: passed.isEmpty
                    ? 'Belum ada jadwal yang lewat.'
                    : '${passed.length} jadwal. Yang berulang tetap ada.',
                onTap:
                    passed.isEmpty ? null : () => Navigator.pop(context, passed),
              ),
              _DeleteChoice(
                icon: Icons.delete_forever_rounded,
                title: 'Semua jadwal',
                body: '${all.length} jadwal di semua tanggal, '
                    'termasuk yang berulang.',
                onTap: () => Navigator.pop(context, all),
              ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    if (identical(chosen, passed) || await _confirmDeleteAll()) {
      if (mounted) _deleteSchedules(chosen);
    }
  }

  Future<bool> _confirmDeleteAll() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus semua jadwal?'),
          content: const Text(
            'Semua jadwal dan alarmnya akan hilang, termasuk yang berulang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, hapus semua'),
            ),
          ],
        ),
      ) ??
      false;

  void _finishForSelectedDate(Map<String, dynamic> schedule) {
    final date = DateUtils.dateOnly(_selectedDate).toIso8601String();
    setState(() {
      schedule['hiddenDates'] = [
        ...?schedule['hiddenDates'] as List<dynamic>?,
        date,
      ];
    });
    _storeSchedules();
    _showMessage('Selesai untuk hari ini');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TemanAppBar.feature(FeatureStyle.jadwalKu),
      body: SafeArea(
        child: Column(
          children: [
            _buildCalendarStrip(),
            const SizedBox(height: 16),
            _buildTabs(),
            const SizedBox(height: 16),
            Expanded(
              child: _isJadwalTab
                  // Alarm yang baru berbunyi langsung ditandai "Sudah lewat".
                  ? StreamBuilder(
                      stream: Alarm.ringing,
                      builder: (_, __) => _buildScheduleTab(),
                    )
                  : _buildAddScheduleForm(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarStrip() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        spacing: 10,
        children: [for (final date in _weekDays) _buildDay(date)],
      ),
    );
  }

  Widget _buildDay(DateTime date) {
    final isSelected = DateUtils.isSameDay(date, _selectedDate);
    final color = isSelected ? Colors.white : context.colors.textPrimary;
    return Semantics(
      selected: isSelected,
      child: Bouncy(
        onTap: () => setState(() => _selectedDate = date),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minWidth: 62),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: isSelected
              ? stickerBox(context, 
                  color: AppColors.primary,
                  radius: 20,
                  edge: edgeOf(AppColors.primary),
                )
              : stickerBox(context, radius: 20),
          child: Column(
            children: [
              Text(
                _getDayNameIndo(date.weekday),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : context.colors.textSecondary,
                ),
              ),
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 24,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Mengubah ke bahasa indonesia
  String _getDayNameIndo(int weekday) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[weekday - 1];
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 12,
        children: [
          _buildTab('Jadwal', Icons.event_note_rounded, showsList: true),
          _buildTab('Tambah', Icons.add_rounded, showsList: false),
        ],
      ),
    );
  }

  Widget _buildTab(String label, IconData icon, {required bool showsList}) {
    final isSelected = _isJadwalTab == showsList;
    final color = isSelected ? AppColors.ink : context.colors.textSecondary;
    return Expanded(
      child: Semantics(
        selected: isSelected,
        child: Bouncy(
          onTap: () => setState(() => _isJadwalTab = showsList),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: isSelected
                ? stickerBox(context, 
                    color: AppColors.accent,
                    radius: 20,
                    edge: edgeOf(AppColors.accent),
                  )
                : stickerBox(context, radius: 20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  Icon(icon, size: 22, color: color),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleTab() {
    final daily = _schedulesOnSelectedDate();
    return Column(
      children: [
        if (_schedules.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    daily.isEmpty ? '' : '${daily.length} kegiatan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _showDeleteMenu,
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.danger,
                  ),
                  icon: const Icon(Icons.delete_sweep_rounded),
                  label: const Text('Hapus jadwal'),
                ),
              ],
            ),
          ),
        Expanded(child: _buildScheduleList(daily)),
      ],
    );
  }

  List<Map<String, dynamic>> _schedulesOnSelectedDate() {
    // Filter jadwal sesuai tanggal yang dipilih di kalender
    final dailySchedules = _schedules.where((s) {
      final DateTime dt = s['dateTime'];
      final String repeat = s['repeatOption'] ?? 'Tidak';
      final calDate =
          DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
      final startDate = DateTime(dt.year, dt.month, dt.day);

      if (isHiddenOn(s, calDate)) {
        return false;
      }

      if (calDate.isBefore(startDate)) {
        return false;
      }

      if (repeat == 'Harian') {
        return true;
      } else if (repeat == 'Mingguan') {
        return calDate.weekday == startDate.weekday;
      }

      return dt.day == _selectedDate.day &&
          dt.month == _selectedDate.month &&
          dt.year == _selectedDate.year;
    }).toList();

    // Menurut jam saja: jadwal berulang menyimpan tanggal pertamanya.
    int minuteOf(Map<String, dynamic> schedule) {
      final DateTime at = schedule['dateTime'];
      return at.hour * 60 + at.minute;
    }

    return dailySchedules..sort((a, b) => minuteOf(a).compareTo(minuteOf(b)));
  }

  Widget _buildScheduleList(List<Map<String, dynamic>> dailySchedules) {
    if (dailySchedules.isEmpty) {
      return TemanMessage(
        // Tanggal lain yang juga kosong tetap disambut maskot.
        key: ValueKey(_selectedDate),
        mood: MaskotMood.tidur,
        title: 'Belum ada kegiatan hari ini',
        body: 'Yuk, buat jadwal supaya tidak lupa.',
        actionLabel: 'Buat jadwal',
        onAction: () => setState(() => _isJadwalTab = false),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: dailySchedules.length,
      itemBuilder: (context, index) {
        final schedule = dailySchedules[index];
        return PopIn(
          key: ValueKey('${schedule['id']}_$_selectedDate'),
          order: index,
          child: _buildScheduleCard(schedule),
        );
      },
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> schedule) {
    final DateTime dt = schedule['dateTime'];
    final isPassed = _isPassed(schedule);
    // Format waktu agar 06:00
    final timeString =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return Dismissible(
      key: Key(schedule['id'] + _selectedDate.toIso8601String()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 32),
      ),
      // Kartunya hilang karena daftarnya dibangun ulang, sama seperti lewat
      // tombol hapus.
      confirmDismiss: (direction) async {
        await _askDelete(schedule);
        return false;
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
        decoration: stickerBox(context),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: isPassed
                    ? context.colors.line
                    : FeatureStyle.jadwalKu.color,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                timeString,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: isPassed
                      ? context.colors.textSecondary
                      : AppColors.ink,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    schedule['title'],
                    style: TextStyle(
                      fontSize: 20,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: context.colors.textPrimary,
                    ),
                  ),
                  if (schedule['repeatOption'] != 'Tidak' &&
                      schedule['repeatOption'] != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: schedule['repeatOption'] == 'Harian'
                            ? FeatureStyle.isyaratKu.color
                            : FeatureStyle.ekspresiKu.color,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        schedule['repeatOption'] == 'Harian'
                            ? 'Setiap hari'
                            : 'Setiap minggu',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    isPassed
                        ? 'Sudah lewat'
                        : 'Nada: ${schedule['ringtone'] ?? 'Default'}',
                    style: TextStyle(
                      fontSize: 14,
                      color: context.colors.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _askDelete(schedule),
              tooltip: 'Hapus ${schedule['title']}',
              color: context.colors.danger,
              icon: const Icon(Icons.delete_outline_rounded, size: 26),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER UNTUK CUPERTINO TIME PICKER ---
  Future<TimeOfDay?> _showCupertinoTimePicker(
      BuildContext context, TimeOfDay initialTime) async {
    var selectedTime = initialTime;
    return showModalBottomSheet<TimeOfDay>(
      context: context,
      builder: (BuildContext builder) {
        return SizedBox(
          height: 300,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Batal',
                            style: TextStyle(color: context.colors.textSecondary))),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Pilih waktu',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: context.colors.textPrimary)),
                      ),
                    ),
                    TextButton(
                        onPressed: () =>
                            Navigator.pop(context, selectedTime),
                        child: Text('Simpan',
                            style: TextStyle(
                                color: context.colors.brand,
                                fontWeight: FontWeight.w800))),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: DateTime(
                      2000, 1, 1, initialTime.hour, initialTime.minute),
                  use24hFormat: true,
                  onDateTimeChanged: (DateTime newDateTime) {
                    selectedTime = TimeOfDay.fromDateTime(newDateTime);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- HELPER UNTUK BULK ADD 5 JADWAL ---
  void _showBulkAddBottomSheet() {
    if (_refuseGuest()) return;
    List<Map<String, dynamic>> bulkItems = [
      {
        'titleCtrl': TextEditingController(text: ''),
        'time': const TimeOfDay(hour: 6, minute: 0)
      },
      {
        'titleCtrl': TextEditingController(text: ''),
        'time': const TimeOfDay(hour: 6, minute: 30)
      },
      {
        'titleCtrl': TextEditingController(text: ''),
        'time': const TimeOfDay(hour: 7, minute: 0)
      },
      {
        'titleCtrl': TextEditingController(text: ''),
        'time': const TimeOfDay(hour: 12, minute: 0)
      },
      {
        'titleCtrl': TextEditingController(text: ''),
        'time': const TimeOfDay(hour: 20, minute: 0)
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Buat 5 jadwal sekaligus',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: context.colors.textPrimary)),
                    const SizedBox(height: 8),
                    Text(
                        'Pilih nada dering yang akan digunakan untuk 5 jadwal ini:',
                        style: TextStyle(color: context.colors.textSecondary, fontSize: 13)),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        await _showRingtonePicker();
                        setModalState(() {});
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedRingtoneMap != null
                              ? context.colors.primarySoft
                              : context.colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _selectedRingtoneMap != null
                                ? context.colors.brand
                                : context.colors.line,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _selectedRingtoneMap != null
                                  ? (_selectedRingtoneMap!['icon'] as IconData? ?? Icons.music_note)
                                  : Icons.music_note_outlined,
                              color: _selectedRingtoneMap != null
                                  ? context.colors.brand
                                  : context.colors.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _recordedVoicePath != null
                                    ? 'Instruksi Suara (Kustom)'
                                    : (_selectedRingtoneMap?['name'] ?? 'Pilih nada dering (bawaan)'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _selectedRingtoneMap != null
                                      ? context.colors.brand
                                      : context.colors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: _selectedRingtoneMap != null
                                  ? context.colors.brand
                                  : context.colors.outline,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...bulkItems.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                controller:
                                    item['titleCtrl'] as TextEditingController,
                                decoration: const InputDecoration(
                                  labelText: 'Kegiatan',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: InkWell(
                                onTap: () async {
                                  final selected =
                                      await _showCupertinoTimePicker(
                                          context, item['time'] as TimeOfDay);
                                  if (selected != null) {
                                    setModalState(
                                        () => item['time'] = selected);
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 14),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${(item['time'] as TimeOfDay).hour.toString().padLeft(2, '0')}:${(item['time'] as TimeOfDay).minute.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: context.colors.brand),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _saveBulkSchedules(bulkItems);
                        },
                        child: const Text('Simpan 5 jadwal',
                            style: TextStyle(
                                fontSize: 18)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _saveBulkSchedules(List<Map<String, dynamic>> items) {
    final filled = [
      for (final item in items)
        (
          title: (item['titleCtrl'] as TextEditingController).text.trim(),
          time: item['time'] as TimeOfDay,
        ),
    ].where((item) => item.title.isNotEmpty).toList();
    if (filled.isEmpty) {
      _showMessage(
        'Belum ada kegiatan yang diisi.',
        color: AppColors.warning,
      );
      return;
    }
    _addSchedules(filled);
  }

  Widget _buildAddScheduleForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TOMBOL BUAT 5 JADWAL
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _showBulkAddBottomSheet,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: const Text('Buat 5 jadwal sekaligus'),
            ),
          ),
          const SizedBox(height: 22),

          Text(
            'Kegiatan baru',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 24),

          // Field Nama Aktivitas
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Nama kegiatan',
              hintText: 'Misalnya sikat gigi',
              prefixIcon: Icon(Icons.edit_note_rounded),
            ),
          ),
          const SizedBox(height: 20),

          // Row untuk Tanggal dan Waktu
          Row(
            children: [
              // Field Tanggal
              Expanded(
                flex: 4,
                child: InkWell(
                  onTap: () async {
                    final selected = await showDatePicker(
                      context: context,
                      initialDate: _formDate,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (selected != null) {
                      setState(() => _formDate = selected);
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal',
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    // Mengecil sedikit di layar sempit, tidak patah di tengah.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${_formDate.day}/${_formDate.month}/${_formDate.year}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Field Waktu
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: () async {
                    final selected =
                        await _showCupertinoTimePicker(context, _formTime);
                    if (selected != null) {
                      setState(() => _formTime = selected);
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Jam',
                      prefixIcon: Icon(Icons.access_time_rounded),
                    ),
                    // Mengecil sedikit di layar sempit, tidak patah di tengah.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${_formTime.hour.toString().padLeft(2, '0')}:${_formTime.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Opsi Pengulangan
          Text(
            'Pengulangan',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: context.colors.textPrimary),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.colors.line),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _repeatOption,
                isExpanded: true,
                icon: Icon(Icons.repeat, color: context.colors.textSecondary),
                items: const [
                  DropdownMenuItem(
                      value: 'Tidak',
                      child: Text('Tidak Berulang',
                          style: TextStyle(fontWeight: FontWeight.w700))),
                  DropdownMenuItem(
                      value: 'Harian',
                      child: Text('Ulangi Setiap Hari',
                          style: TextStyle(fontWeight: FontWeight.w700))),
                  DropdownMenuItem(
                      value: 'Mingguan',
                      child: Text('Ulangi Setiap Minggu',
                          style: TextStyle(fontWeight: FontWeight.w700))),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _repeatOption = val);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ===== NADA DERING SECTION =====
          Text(
            'Nada dering',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Tombol pilih nada dering
          GestureDetector(
            onTap: _showRingtonePicker,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: _selectedRingtoneMap != null
                    ? context.colors.primarySoft
                    : context.colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedRingtoneMap != null
                      ? context.colors.brand
                      : context.colors.line,
                  width: _selectedRingtoneMap != null ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _selectedRingtoneMap != null
                          ? AppColors.primary
                          : context.colors.line,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _selectedRingtoneMap != null
                          ? (_selectedRingtoneMap!['icon'] as IconData? ??
                              Icons.music_note)
                          : Icons.music_note_outlined,
                      color: _selectedRingtoneMap != null
                          ? Colors.white
                          : context.colors.textSecondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedRingtoneMap != null
                              ? 'Nada dering dipilih'
                              : 'Belum dipilih',
                          style: TextStyle(
                            fontSize: 12,
                            color: _selectedRingtoneMap != null
                                ? context.colors.brand
                                : context.colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _selectedRingtoneMap?['name'] ??
                              'Ketuk untuk memilih nada dering',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: _selectedRingtoneMap != null
                                ? FontWeight.w800
                                : FontWeight.w700,
                            color: _selectedRingtoneMap != null
                                ? context.colors.textPrimary
                                : context.colors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: _selectedRingtoneMap != null
                        ? context.colors.brand
                        : context.colors.outline,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ===== SUARA ORANG TUA SECTION =====
          Text(
            'Instruksi suara sendiri',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: context.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isRecording
                  ? context.colors.dangerSoft
                  : context.colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isRecording
                    ? context.colors.danger
                    : (_recordedVoicePath != null
                        ? AppColors.primary
                        : context.colors.line),
                width: _isRecording || _recordedVoicePath != null ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                if (_recordedVoicePath == null)
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _toggleRecording,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _isRecording
                                ? AppColors.danger
                                : AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isRecording
                                ? Icons.stop_rounded
                                : Icons.mic_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isRecording
                                  ? 'Sedang merekam…'
                                  : 'Rekam instruksi',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: _isRecording
                                    ? context.colors.danger
                                    : context.colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isRecording
                                  ? 'Ketuk lagi untuk berhenti'
                                  : 'Pakai suaramu sendiri sebagai alarm',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _playRecordedVoice,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isPlayingRecordedVoice
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Suara berhasil direkam',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: context.colors.brand,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Ini akan membatalkan nada dering biasa',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _deleteRecordedVoice,
                        icon:
                            Icon(Icons.delete_outline, color: context.colors.danger),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 40),

          // Tombol Simpan
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _saveSchedule,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Simpan jadwal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 14,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _deleteRecordedVoice();
                    setState(_resetForm);
                  },
                  child: const Text('Kosongkan'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Ke Beranda'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

/// Satu pilihan di menu "Hapus jadwal". Tanpa [onTap], pilihannya mati.
class _DeleteChoice extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  const _DeleteChoice({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isOn = onTap != null;
    return Semantics(
      button: true,
      enabled: isOn,
      child: Bouncy(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: stickerBox(
            context,
            color: isOn ? colors.dangerSoft : colors.surface,
          ),
          child: Row(
            spacing: 14,
            children: [
              Icon(
                icon,
                size: 30,
                color: isOn ? colors.danger : colors.textSecondary,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isOn ? colors.textPrimary : colors.textSecondary,
                      ),
                    ),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// Ringtone Picker Sheet Widget
// ============================================================
class _RingtonePickerSheet extends StatefulWidget {
  final List<Map<String, dynamic>> assetRingtones;
  final List<Map<String, dynamic>> customRingtones;
  final Map<String, dynamic>? selectedMap;
  final ValueListenable<String?> previewing;
  final Future<void> Function(Map<String, dynamic>) onPreview;
  final VoidCallback onStopPreview;
  final Future<void> Function() onPickCustomMusic;
  final void Function(Map<String, dynamic>) onSelect;

  const _RingtonePickerSheet({
    required this.assetRingtones,
    required this.customRingtones,
    required this.selectedMap,
    required this.previewing,
    required this.onPreview,
    required this.onStopPreview,
    required this.onPickCustomMusic,
    required this.onSelect,
  });

  @override
  State<_RingtonePickerSheet> createState() => _RingtonePickerSheetState();
}

class _RingtonePickerSheetState extends State<_RingtonePickerSheet> {
  int _tabIndex = 0; // 0 = Nada Aplikasi, 1 = Musik Saya

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: context.colors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Title
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.library_music,
                          color: context.colors.brand, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Pilih nada dering',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: context.colors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              // Tab bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.colors.primarySoft,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      _tabButton('Nada aplikasi', 0),
                      _tabButton('Musik saya', 1),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Content
              Expanded(
                child: _tabIndex == 0
                    ? _buildAssetRingtonesTab(scrollController)
                    : _buildCustomMusicTab(scrollController),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tabButton(String label, int idx) {
    final isActive = _tabIndex == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabIndex = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: isActive ? Colors.white : context.colors.brand,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAssetRingtonesTab(ScrollController sc) {
    if (widget.assetRingtones.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.music_off,
                    size: 40, color: context.colors.brand),
              ),
              const SizedBox(height: 20),
              const Text(
                'Belum ada nada dering',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Tambahkan file musik Anda ke folder assets/audio/ lalu daftarkan di pubspec.yaml',
                style: TextStyle(
                    fontSize: 13, color: context.colors.textSecondary, height: 1.5),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: sc,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: widget.assetRingtones.length,
      itemBuilder: (context, index) => _ringtoneTile(
        widget.assetRingtones[index],
        Icons.music_note_rounded,
      ),
    );
  }

  Widget _ringtoneTile(Map<String, dynamic> r, IconData icon) {
    final name = r['name'] as String;
    final isSelected = widget.selectedMap?['name'] == name;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isSelected ? context.colors.primarySoft : context.colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? context.colors.brand : context.colors.line,
          width: 2,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        leading: PictureTile(
          color: FeatureStyle.jadwalKu.color,
          icon: icon,
          size: 44,
        ),
        title: Text(
          name,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: context.colors.textPrimary,
            fontSize: 16,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder(
              valueListenable: widget.previewing,
              builder: (context, previewing, _) {
                final isPreviewing = previewing == name;
                return IconButton(
                  onPressed: () {
                    if (isPreviewing) {
                      widget.onStopPreview();
                    } else {
                      widget.onPreview(r);
                    }
                  },
                  tooltip: isPreviewing ? 'Hentikan' : 'Dengarkan',
                  color: isPreviewing
                      ? context.colors.danger
                      : context.colors.brand,
                  icon: Icon(
                    isPreviewing
                        ? Icons.stop_circle_rounded
                        : Icons.play_circle_rounded,
                    size: 30,
                  ),
                );
              },
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: isSelected ? context.colors.brand : context.colors.outline,
              size: 24,
            ),
          ],
        ),
        onTap: () => widget.onSelect(r),
      )),
    );
  }

  Widget _buildCustomMusicTab(ScrollController sc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.onPickCustomMusic,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Pilih musik dari HP'),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.customRingtones.isEmpty)
            const Expanded(
              child: TemanMessage(
                mood: MaskotMood.tidur,
                title: 'Belum ada musik dipilih',
                body: 'Musik dari HP yang kamu pilih akan muncul di sini.',
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: sc,
                itemCount: widget.customRingtones.length,
                itemBuilder: (context, index) => _ringtoneTile(
                  widget.customRingtones[index],
                  Icons.library_music_rounded,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
