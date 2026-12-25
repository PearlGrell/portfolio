import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/in_view.dart';
import 'package:portfolio/widgets/press.dart';

/// Figma work, laid out like prints on a table, at uneven sizes and angles.
class Designs extends StatelessWidget {
  const Designs({super.key});

  // Index, left, top, width (thousandths of the page), degrees.
  static const _spots = [
    (0, 30.0, 268.0, 372.0, .7),
    (2, 424.0, 50.0, 546.0, -1.1),
    (3, 640.0, 462.0, 318.0, 1.6),
    (1, 142.0, 560.0, 450.0, -.8),
  ];

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context);
    final k = s.width / 1000;
    final title = Text('Drawn\nin Figma',
        style: type(s.wide ? 74 * k : 62 * s.u, wdth: 92, wght: 900, color: Hue.black, height: .92));
    return Printed(
      color: Hue.paper,
      child: s.wide
          ? SizedBox(
              height: 880 * k,
              child: Stack(clipBehavior: Clip.hardEdge, children: [
                Positioned(left: s.gutter, top: 52 * k, child: title),
                for (final (i, x, y, w, turn) in _spots)
                  Positioned(left: x * k, top: y * k, child: _Sheet(index: i, width: w * k, turn: turn, caption: s.small(17))),
              ]),
            )
          : Padding(
              padding: EdgeInsets.symmetric(vertical: 44 * s.u),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: EdgeInsets.only(left: s.gutter), child: title),
                for (final (n, spot) in _spots.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: 30 * s.u, left: const [20.0, 62, 20, 96][n] * s.u),
                    child: _Sheet(
                      index: spot.$1,
                      width: s.width - const [70.0, 82, 110, 116][n] * s.u,
                      turn: spot.$5,
                      caption: s.small(15),
                    ),
                  ),
              ]),
            ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.index, required this.width, required this.turn, required this.caption});
  final int index;
  final double width, turn, caption;

  @override
  Widget build(BuildContext context) {
    final (name, what, file, ratio, url) = designs[index];
    return InView(
      duration: const Duration(milliseconds: 750),
      at: .95,
      builder: (context, run) => Press(
        url: url,
        label: '$name in Figma. $what',
        builder: (context, hot) => AnimatedBuilder(
          animation: run,
          builder: (context, child) {
            // Dropped on the table: slides in turned too far, then settles.
            final t = part(run.value, 0, 1);
            return Transform.translate(
              offset: Offset(0, (1 - t) * width * .22),
              child: Transform.rotate(angle: (turn * (1 - hot) + (1 - t) * turn.sign * 7) * .01745, child: child),
            );
          },
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: width,
              height: width / ratio,
              decoration: const BoxDecoration(
                color: Hue.black,
                boxShadow: [BoxShadow(color: Color(0x40101214), offset: Offset(5, 6))],
              ),
              // Grey like the rest of the page until someone looks closer.
              child: ColorFiltered(colorFilter: _saturate(hot), child: Image.network('public/designs/$file.png',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox())),
            ),
            Container(
              color: Color.lerp(Hue.paper, Hue.black, hot),
              padding: EdgeInsets.fromLTRB(hot * 8, 7, 8, 5),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: name, style: type(caption, wdth: 82, wght: 780, color: Color.lerp(Hue.black, Hue.paper, hot)!)),
                TextSpan(text: '  $what', style: type(caption, wdth: 72, wght: 540, color: Color.lerp(Hue.black, Hue.paper, hot)!)),
              ])),
            ),
          ]),
        ),
      ),
    );
  }
}

ColorFilter _saturate(double s) {
  const r = .2126, g = .7152, b = .0722;
  final k = 1 - s;
  return ColorFilter.matrix([
    r * k + s, g * k, b * k, 0, 0, //
    r * k, g * k + s, b * k, 0, 0, //
    r * k, g * k, b * k + s, 0, 0, //
    0, 0, 0, 1, 0,
  ]);
}
