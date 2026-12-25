import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

ui.Image? _tile;

Future<void> loadGrain() async {
  final bytes = await rootBundle.load('assets/print/grain.png');
  final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
  _tile = (await codec.getNextFrame()).image;
}

/// A flat block of ink with paper grain and small flecks printed into it.
/// The grain belongs to the block, so it scrolls with it.
class Printed extends StatelessWidget {
  const Printed({
    super.key,
    required this.color,
    required this.child,
    this.strength = .8,
  });

  final Color color;
  final double strength;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _GrainPainter(
      strength,
      MediaQuery.devicePixelRatioOf(context).clamp(1.0, 1.6),
    ),
    child: ColoredBox(color: color, child: child),
  );
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter(this.strength, this.density);
  final double strength, density;

  @override
  void paint(Canvas canvas, Size size) {
    final tile = _tile;
    if (tile == null) return;
    final scale = Matrix4.diagonal3Values(1 / density, 1 / density, 1);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, strength)
        ..shader = ImageShader(
          tile,
          TileMode.repeated,
          TileMode.repeated,
          scale.storage,
        ),
    );
  }

  @override
  bool shouldRepaint(_GrainPainter old) =>
      old.strength != strength || old.density != density;

  @override
  bool? hitTest(Offset position) => false;
}
