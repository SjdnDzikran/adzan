import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// The big picture at the top of the screen. It follows the sky: one scene
/// for each prayer period, crossfading when the period changes.
class Scene extends StatelessWidget {
  const Scene({super.key, required this.period});

  /// One of Subuh, Dzuhur, Ashar, Maghrib or Isya.
  final String period;

  /// Isya is the only night scene, so the status bar turns light over it.
  static bool isDark(String period) => period == 'Isya';

  /// Shown while an image loads, or if one is missing.
  static const _sky = {
    'Subuh': Color(0xFFCBD3F2),
    'Dzuhur': Color(0xFFBFE3FA),
    'Ashar': Color(0xFFF8E2B8),
    'Maghrib': Color(0xFFF7C3A8),
    'Isya': Color(0xFF1E2550),
  };

  @override
  Widget build(BuildContext context) {
    final sky = _sky[period] ?? Palette.paper;
    return ColoredBox(
      color: sky,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 900),
        switchInCurve: easeOut,
        switchOutCurve: easeOut,
        layoutBuilder: (current, previous) =>
            Stack(fit: StackFit.expand, children: [...previous, ?current]),
        child: Image.asset(
          'assets/images/scene_${period.toLowerCase()}.png',
          key: ValueKey(period),
          fit: BoxFit.cover,
          // The subject sits a little below the middle; crop sky first.
          alignment: const Alignment(0, 0.35),
          errorBuilder: (_, _, _) => ColoredBox(color: sky),
        ),
      ),
    );
  }
}
