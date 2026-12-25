import 'package:flutter/widgets.dart';

/// Paper and black. Red is for accents only.
abstract final class Hue {
  static const paper = Color(0xFFE9ECEF);
  static const black = Color(0xFF101214);
  static const white = Color(0xFFF4F6F8);
  static const mute = Color(0xFF98A1AB);
  static const red = Color(0xFFFF4A3D);
  static const deepRed = Color(0xFFC22A1E);
}

/// Anybody has a width axis (50 to 150) next to weight. Most of the hierarchy
/// on this page comes from width.
TextStyle type(
  double size, {
  double wdth = 78,
  double wght = 600,
  Color color = Hue.white,
  double height = 1.1,
}) => TextStyle(
  fontFamily: 'Anybody',
  fontSize: size,
  height: height,
  color: color,
  decoration: TextDecoration.none,
  fontVariations: [FontVariation('wdth', wdth), FontVariation('wght', wght)],
);

/// Page metrics. Wide layouts scale like a poster; narrow ones restack.
class Sheet {
  const Sheet._(this.width, this.height, this.wide, this.u);

  factory Sheet.of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 820;
    final u = wide
        ? (size.width / 1000).clamp(.85, 1.8)
        : (size.width / 400).clamp(.8, 1.7);
    return Sheet._(size.width, size.height, wide, u);
  }

  final double width, height, u;
  final bool wide;

  double get gutter => (wide ? 30 : 20) * u;

  /// Small text stops shrinking before it becomes hard to read.
  double small(double size) => (size * u).clamp(15, 28);
}
