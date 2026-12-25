import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/in_view.dart';
import 'package:portfolio/widgets/press.dart';

typedef _Art = CustomPainter Function(Animation<double> t, Animation<double> clock);

class _Project {
  const _Project(this.name, this.note, this.url, this.ms, this.art);
  final String name, note, url;
  final int ms;
  final _Art art;
}

final _projects = [
  _Project('Vibez', 'Music rooms with a DJ, in sync', '$github/vibez', 900, _Levels.new),
  _Project('Marginalia', 'A book reader you can ask questions, offline', '$github/marginalia', 1700, _Page.new),
  _Project('The Archive', 'A blog for prose and poetry', 'https://the-archive-sigma.vercel.app', 1700, _Verse.new),
  _Project('Synapse', 'A prompt, then an outline, then a draft', '$github/Synapse', 2200, _Outline.new),
  _Project('XIV', 'My own language, in C++', '$github/XIV', 3200, _Program.new),
];

/// An index of five lines. One is always open and the others give it their
/// space, so the list keeps its length and nothing below it moves.
class Projects extends StatefulWidget {
  const Projects({super.key});

  @override
  State<Projects> createState() => _ProjectsState();
}

class _ProjectsState extends State<Projects> {
  int _open = 0;

  @override
  Widget build(BuildContext context) => Printed(
    color: Hue.paper,
    strength: .6,
    child: InView(
      builder: (context, run) => AnimatedBuilder(
        animation: run,
        builder: (context, _) => Column(children: [
          for (final (i, p) in _projects.indexed)
            _Row(project: p, open: i == _open && run.value > 0, onOpen: () => setState(() => _open = i)),
        ]),
      ),
    ),
  );
}

class _Row extends StatefulWidget {
  const _Row({required this.project, required this.open, required this.onOpen});
  final _Project project;
  final bool open;
  final VoidCallback onOpen;

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> with TickerProviderStateMixin {
  late final _size = AnimationController(vsync: this, duration: const Duration(milliseconds: 480));
  late final _draw = AnimationController(vsync: this, duration: Duration(milliseconds: widget.project.ms));
  late final _clock = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  late final _painter = widget.project.art(_draw, _clock);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Row old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open) _sync();
  }

  void _sync() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _size.value = widget.open ? 1 : 0;
      _draw.value = 1;
      _clock.stop();
    } else if (widget.open) {
      _size.forward();
      _draw.forward(from: 0);
      _clock.repeat();
    } else {
      _size.reverse();
      _clock.stop();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _draw.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context), p = widget.project;
    double mix(double a, double b, double t) => a + (b - a) * t;
    return MouseRegion(
      onEnter: (_) => widget.onOpen(),
      child: Focus(
        canRequestFocus: false,
        onFocusChange: (v) => v ? widget.onOpen() : null,
        child: Press(
          url: p.url,
          label: '${p.name}. ${p.note}',
          // A first tap opens the line, a second one follows it.
          onTap: widget.open ? null : widget.onOpen,
          builder: (context, hot) => AnimatedBuilder(
            animation: _size,
            builder: (context, _) {
              final t = Curves.easeInOutCubic.transform(_size.value);
              final ink = Color.lerp(Hue.black, Hue.white, t)!;
              final h = (s.wide ? mix(76, 344, t) : mix(64, 372, t)) * s.u;
              return ClipRect(
                child: Container(
                  height: h,
                  decoration: BoxDecoration(
                    color: Color.lerp(Hue.black.withValues(alpha: 0), Hue.black, t),
                    border: Border(top: BorderSide(color: Hue.black, width: 2 * (1 - t))),
                  ),
                  child: Stack(children: [
                    if (t > .02)
                      Positioned(
                        left: s.wide ? s.width * .54 : s.gutter,
                        right: s.wide ? s.gutter * 1.6 : s.gutter,
                        top: (s.wide ? 38 : 128) * s.u,
                        height: (s.wide ? 268 : 212) * s.u,
                        child: Opacity(opacity: t, child: RepaintBoundary(child: CustomPaint(painter: _painter))),
                      ),
                    Positioned(
                      left: s.gutter,
                      top: (s.wide ? mix(9, 30, t) : mix(11, 20, t)) * s.u,
                      child: Text(p.name,
                          softWrap: false,
                          style: type((s.wide ? mix(48, 92, t) : mix(34, 50, t)) * s.u,
                              wdth: mix(56, p.name.length > 10 ? 66 : 84, t), wght: mix(620, 860, t), color: ink, height: 1.15)),
                    ),
                    Positioned(
                      left: s.wide ? mix(s.width * .54, s.gutter, t) : s.gutter,
                      top: (s.wide ? mix(25, 146, t) : 82) * s.u,
                      width: (s.wide ? 430 : 300) * s.u,
                      child: Opacity(
                        opacity: s.wide ? 1 : t,
                        child: Text(p.note, style: type(s.small(20), wdth: 74, wght: 540, color: ink, height: 1.2)),
                      ),
                    ),
                    if (s.wide)
                      Positioned(
                        left: s.gutter,
                        bottom: 34 * s.u,
                        child: Opacity(opacity: t, child: Arrow(size: 30 * s.u, color: ink, hot: hot)),
                      ),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

abstract class _Drawing extends CustomPainter {
  _Drawing(this.t, this.clock) : super(repaint: Listenable.merge([t, clock]));
  final Animation<double> t, clock;

  void bar(Canvas c, Color color, double x, double y, double w, double h) {
    if (w > 0) c.drawRect(Rect.fromLTWH(x, y, w, h), Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Vibez: levels at 120 beats a minute.
class _Levels extends _Drawing {
  _Levels(super.t, super.clock);

  @override
  void paint(Canvas canvas, Size size) {
    const n = 23;
    final step = size.width / n, beat = clock.value * 16;
    final paint = Paint()..color = Hue.white, kick = Paint()..color = Hue.red;
    final pulse = math.pow(1 - beat % 1, 2);
    for (var i = 0; i < n; i++) {
      final low = math.exp(-i / 6);
      final own = math.sin(i * 2.4 + clock.value * math.pi * 2 * (3 + i % 5)).abs();
      final level = .1 + .3 * (.5 + .5 * math.sin(i * 1.7)) + .42 * low * pulse + .26 * own * (1 - low);
      final h = size.height * level.clamp(.06, 1) * part(t.value, i / n * .5, .5 + i / n * .5);
      canvas.drawRect(Rect.fromLTWH(i * step, size.height - h, step * .62, h), i < 3 ? kick : paint);
    }
  }
}

/// Marginalia: a page, a highlighted line and a note beside it.
class _Page extends _Drawing {
  _Page(super.t, super.clock);
  static const _lines = [.94, .98, .91, .97, .62, 0.0, .95, .99, .93, .96, .41];

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / _lines.length, x = size.width * .2, w = size.width * .8, v = t.value;
    final mark = part(v, .3, .7, Curves.easeInOutQuad);
    if (mark > 0) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(x - 8, 0, (w + 16) * mark, size.height));
      // Drawn by hand, so it does not sit level.
      canvas.drawPath(
        Path()
          ..moveTo(x - 6, row * 1.75)
          ..quadraticBezierTo(x + w * .5, row * 1.5, x + w + 4, row * 1.72)
          ..lineTo(x + w, row * 3.85)
          ..quadraticBezierTo(x + w * .4, row * 4.05, x - 3, row * 3.8)
          ..close(),
        Paint()..color = Hue.red,
      );
      canvas.restore();
    }
    for (var i = 0; i < _lines.length; i++) {
      bar(canvas, Hue.white, x, row * (i + .3), w * _lines[i], row * .26);
    }
    void pen(Path path, double from, double to) {
      final k = part(v, from, to, Curves.linear);
      if (k == 0) return;
      for (final m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * k), Paint()
          ..color = Hue.white
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.width * .008);
      }
    }

    final m = x * .78;
    pen(Path()..moveTo(m, row * 1.6)..quadraticBezierTo(m - row * .5, row * 2.8, m + 2, row * 4.0), .66, .8);
    // A question mark, since the book can be asked.
    pen(
      Path()
        ..moveTo(m * .22, row * 2.3)
        ..cubicTo(m * .22, row * 1.4, m * .66, row * 1.5, m * .6, row * 2.3)
        ..cubicTo(m * .56, row * 2.8, m * .4, row * 2.8, m * .41, row * 3.4),
      .78, .94,
    );
    pen(Path()..moveTo(m * .41, row * 3.95)..lineTo(m * .415, row * 4.0), .94, 1);
  }
}

/// The Archive: a block of prose breaks into verse. Its editor keeps line breaks.
class _Verse extends _Drawing {
  _Verse(super.t, super.clock);
  static const _verse = [.62, .48, .71, .33, 0.0, .55, .67, .4, .52];

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / _verse.length;
    const ink = Hue.white;
    for (var i = 0; i < _verse.length; i++) {
      final k = part(t.value, .25 + i * .05, .6 + i * .05, Curves.easeInOutCubic);
      final indent = i.isOdd ? size.width * .09 * k : 0.0;
      final w = size.width * (1 + (_verse[i] - 1) * k);
      bar(canvas, ink.withValues(alpha: .86), indent, row * (i + .3), w, row * .3);
      if (i == _verse.length - 1 && (clock.value * 8) % 1 < .55) {
        bar(canvas, Hue.red, indent + w + 8, row * (i + .08), 3, row * .74);
      }
    }
  }
}

/// Synapse: one line becomes an outline, and each heading fills with text.
class _Outline extends _Drawing {
  _Outline(super.t, super.clock);
  static const _drafts = [[1.0, .82, .4], [.93, .66], [.98, .9, .55]];

  @override
  void paint(Canvas canvas, Size size) {
    final row = size.height / 14, w = size.width, v = t.value;
    const head = Hue.white, body = Color(0xFF5B6269);
    final wire = Paint()
      ..color = Hue.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    bar(canvas, head, 0, 0, w * .62 * part(v, 0, .2, Curves.linear), row * .55);
    var y = row * 2.2;
    for (var i = 0; i < 3; i++) {
      final from = .18 + i * .1, grow = part(v, from, from + .18);
      if (grow > 0) {
        final path = (Path()
              ..moveTo(row * .4, row * .55)
              ..lineTo(row * .4, y + row * .27)
              ..lineTo(w * .1, y + row * .27))
            .computeMetrics()
            .first;
        canvas.drawPath(path.extractPath(0, path.length * grow), wire);
      }
      bar(canvas, head, w * .12, y, w * const [.34, .48, .27][i] * part(v, from + .1, from + .25), row * .55);
      for (var j = 0; j < _drafts[i].length; j++) {
        y += row;
        final a = .52 + i * .1 + j * .05;
        bar(canvas, body, w * .12, y, w * .88 * _drafts[i][j] * part(v, a, a + .15, Curves.linear), row * .45);
      }
      y += row * 1.7;
    }
  }
}

/// program/main.xiv from the XIV repository, as committed.
const _source = '''
(@nullable)
func<int> main() {
    let a<int> = 10;
    let b<int> = 20;
    let str<string> = "hello world";
    for(a=10;a < 20; a++) {
        printf(a);
    }
    return a+b;
}''';

class _Program extends _Drawing {
  _Program(super.t, super.clock);
  static final _tokens = RegExp(r'"[^"]*"|@\w+|\w+|\s+|[^\w\s]').allMatches(_source).toList();

  @override
  void paint(Canvas canvas, Size size) {
    final upTo = (t.value * _source.length).ceil();
    final font = math.min(size.height / 10 / 1.42, size.width / 36 / .612);
    final text = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        style: TextStyle(fontFamily: 'SpaceMono', fontSize: font, height: 1.42, color: Hue.white),
        children: [
          for (final m in _tokens)
            if (m.start < upTo)
              TextSpan(
                text: _source.substring(m.start, math.min(m.end, upTo)),
                style: switch (m[0]!) {
                  'func' || 'let' || 'for' || 'return' => const TextStyle(color: Hue.red),
                  final w when w.startsWith('"') || w.startsWith('@') => const TextStyle(color: Hue.mute),
                  _ => null,
                },
              ),
        ],
      ),
    )..layout();
    text.paint(canvas, Offset.zero);
    text.dispose();
  }
}
