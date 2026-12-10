import 'package:material_ui/material_ui.dart';

/// Tokens taken from the Allo specimen site (allo.joshpuckett.me):
/// paper #fcfcfc, ink #111, hairline rules at 5–12% ink, one bright "spot".
abstract final class Palette {
  static const paper = Color(0xFFFCFCFC);
  static const ink = Color(0xFF111111);
  static const dim = Color(0xFF7E7E7E); // ink 55% over paper
  static const rule = Color(0x1F111111); // ink 12%
  static const line = Color(0x0D111111); // ink 5%
  static const spot = Color(0xFFFF8D28); // Allo --c3, warm orange
}

/// Allo's own easing: cubic-bezier(.2, 0, 0, 1). Strong ease-out.
const easeOut = Cubic(0.2, 0, 0, 1);

/// Allo at roundness 50 (the "friendly" default) and a given weight.
TextStyle allo(
  double size, {
  double weight = 400,
  Color color = Palette.ink,
  double? height,
  double? tracking,
}) {
  return TextStyle(
    fontFamily: 'Allo',
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: tracking,
    fontVariations: [
      FontVariation('wght', weight),
      const FontVariation('ROND', 50),
    ],
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
