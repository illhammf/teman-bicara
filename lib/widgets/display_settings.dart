import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/feature_style.dart';
import '../services/app_settings.dart';
import '../services/sound_fx.dart';
import 'bouncy.dart';
import 'sticker_box.dart';

/// Isi "Tampilan & Suara" di Profil: tema dan efek suara.
class DisplaySettings extends StatelessWidget {
  const DisplaySettings({super.key});

  static const _themes = [
    (ThemeMode.system, Icons.phone_android_rounded, 'Ikuti HP'),
    (ThemeMode.light, Icons.wb_sunny_rounded, 'Terang'),
    (ThemeMode.dark, Icons.nightlight_round, 'Gelap'),
  ];

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;
    final title = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: context.colors.textPrimary,
    );
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Text('Warna layar', style: title),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            child: Row(
              spacing: 8,
              children: [
                for (final (mode, icon, label) in _themes)
                  Expanded(
                    child: _ThemeChoice(
                      icon: icon,
                      label: label,
                      selected: settings.themeMode == mode,
                      onTap: () => settings.setThemeMode(mode),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(indent: 20, endIndent: 20, height: 1.5),
          SwitchListTile(
            key: const ValueKey('sound_effects_switch'),
            contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
            secondary: PictureTile(
              color: FeatureStyle.ekspresiKu.color,
              size: 46,
              icon: Icons.music_note_rounded,
            ),
            title: Text('Efek suara', style: title),
            subtitle: Text(
              'Bunyi kecil saat menekan dan bermain',
              style: TextStyle(
                fontSize: 14,
                color: context.colors.textSecondary,
              ),
            ),
            value: settings.soundEffects,
            onChanged: (on) {
              settings.setSoundEffects(on);
              // Contoh bunyinya; senyap bila baru dimatikan.
              SoundFx.play(Sfx.obrol);
            },
          ),
        ],
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : context.colors.textPrimary;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Bouncy(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          height: 76,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : context.colors.primarySoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 28,
                  color: selected ? AppColors.accent : context.colors.brand,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
