import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/in_view.dart';

/// Lines of type that always fill the full measure.
///
/// Every letter has its own value on the font's width axis. Letters near the
/// pointer get wider, the others give up the space, and the line never changes
/// length. On entry a red plate prints first and the black one lands on top of
/// it, slightly out of register.
class FitType extends StatefulWidget {
  const FitType({
    super.key,
    required this.lines,
    required this.capHeight,
    required this.gap,
    required this.color,
    this.plate,
    this.descent = 0,
    this.wght = 900,
    this.entry = const AlwaysStoppedAnimation(1),
  });

  final List<String> lines;
  final double capHeight, gap, descent, wght;
  final Color color;
  final Color? plate;
  final Animation<double> entry;

  @override
  State<FitType> createState() => _FitTypeState();
}

class _FitTypeState extends State<FitType> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _pull = _Pull();
  Offset _target = Offset.zero;
  double _targetForce = 0;
  Duration _last = Duration.zero;

  void _aim(Offset at, double force) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    if (_pull.force < .01) _pull.at = at;
    if (force > 0) _target = at;
    _targetForce = force;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    final k = 1 - math.exp(-dt * 9);
    _pull.move(
      Offset.lerp(_pull.at, _target, k)!,
      _pull.force + (_targetForce - _pull.force) * k,
    );
    if ((_pull.at - _target).distance < .3 &&
        (_pull.force - _targetForce).abs() < .002) {
      _pull.move(_target, _targetForce);
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.lines.length;
    final h = widget.capHeight * n + widget.gap * (n - 1) + widget.descent;
    return Semantics(
      label: widget.lines.join(' '),
      child: MouseRegion(
        opaque: false,
        onHover: (e) => _aim(e.localPosition, 1),
        onExit: (e) => _aim(e.localPosition, 0),
        child: Listener(
          onPointerDown: (e) => _aim(e.localPosition, 1),
          onPointerMove: (e) => _aim(e.localPosition, 1),
          onPointerUp: (e) => _aim(e.localPosition, 0),
          onPointerCancel: (e) => _aim(e.localPosition, 0),
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size(double.infinity, h),
              painter: _FitPainter(widget, _pull),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pull extends ChangeNotifier {
  Offset at = Offset.zero;
  double force = 0;

  void move(Offset a, double f) {
    at = a;
    force = f;
    notifyListeners();
  }
}

class _FitPainter extends CustomPainter {
  _FitPainter(this.w, this.pull)
    : super(repaint: Listenable.merge([pull, w.entry]));

  final FitType w;
  final _Pull pull;

  static const _cap = .675; // cap height of Anybody, in ems
  static const _stops = [50.0, 75.0, 100.0, 125.0, 150.0];
  static final _advances = <(String, double), List<double>>{};
  static final _kerns = <(String, double), double>{};
  static final _glyphs = <(String, int, double, double, int), TextPainter>{};

  static TextPainter _lay(String s, double size, double wdth, double wght, Color c) =>
      TextPainter(
        text: TextSpan(text: s, style: type(size, wdth: wdth, wght: wght, color: c, height: 1)),
        textDirection: TextDirection.ltr,
      )..layout();

  static double _measure(String s, double wdth, double wght) {
    final p = _lay(s, 200, wdth, wght, Hue.black);
    final v = p.width / 200;
    p.dispose();
    return v;
  }

  double _advance(String s, double wdth) {
    final a = _advances[(s, w.wght)] ??= [
      for (final stop in _stops) _measure(s, stop, w.wght),
    ];
    final x = ((wdth.clamp(50, 150) - 50) / 25).toDouble();
    final i = x.floor().clamp(0, 3);
    return a[i] + (a[i + 1] - a[i]) * (x - i);
  }

  double _kern(String a, String b) => _kerns[(a + b, w.wght)] ??=
      _measure(a + b, 100, w.wght) - _advance(a, 100) - _advance(b, 100);

  TextPainter _glyph(String s, double wdth, double size, Color c) {
    // Two-unit steps keep the number of font instances small. The remainder is
    // made up by a scale of a percent or two.
    final step = (wdth / 2).round();
    if (_glyphs.length > 1500) {
      for (final p in _glyphs.values) {
        p.dispose();
      }
      _glyphs.clear();
    }
    return _glyphs[(s, step, size, w.wght, c.toARGB32())] ??=
        _lay(s, size, step * 2.0, w.wght, c);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final em = w.capHeight / _cap;
    final t = w.entry.value;
    for (var i = 0; i < w.lines.length; i++) {
      final base = w.capHeight * (i + 1) + w.gap * i;
      _line(canvas, size.width, w.lines[i], em, base, part(t, i * .14, .8 + i * .14, Curves.linear), i);
    }
  }

  void _line(Canvas canvas, double width, String text, double em, double base, double t, int row) {
    if (t <= 0) return;
    final n = text.length;
    final kerns = [for (var i = 0; i < n - 1; i++) _kern(text[i], text[i + 1])];
    final wave = part(t, .1, 1, Curves.easeInOutCubic);
    final near = pull.force *
        math.exp(-math.pow((pull.at.dy - (base - w.capHeight / 2)) / (w.capHeight * .9), 2));

    // How much wider than its neighbours each letter wants to be.
    final want = List<double>.generate(n, (i) {
      final x = (i + .5) / n;
      final d = (pull.at.dx / width - x) / .17;
      final pointer = 95 * near * math.exp(-d * d);
      final front = (wave * 1.5 - .25 - x) / .2;
      final entry = wave < 1 ? 80 * math.exp(-front * front) * (1 - wave) : 0;
      return pointer + entry;
    });

    // One shared offset makes the line exactly as long as the measure.
    double length(double shift) {
      var sum = 0.0;
      for (var i = 0; i < n; i++) {
        final v = (shift + want[i]).clamp(50.0, 150.0);
        sum += _advance(text[i], v) * em;
        if (i < n - 1) sum += kerns[i] * em * v / 100;
      }
      return sum;
    }

    var lo = -100.0, hi = 150.0;
    for (var k = 0; k < 18; k++) {
      final mid = (lo + hi) / 2;
      length(mid) < width ? lo = mid : hi = mid;
    }
    final fit = width / length(lo);

    void plate(Color color, Offset offset, double reveal) {
      if (reveal <= 0) return;
      canvas.save();
      if (reveal < 1) {
        // The edge of the plate is not square to the page.
        final x = reveal * (width + 60) - 30;
        canvas.clipPath(Path()
          ..moveTo(-40, base - em * 1.1)
          ..lineTo(x + 26, base - em * 1.1)
          ..lineTo(x - 26, base + em * .4)
          ..lineTo(-40, base + em * .4)
          ..close());
      }
      var x = offset.dx;
      for (var i = 0; i < n; i++) {
        final v = (lo + want[i]).clamp(50.0, 150.0);
        final g = _glyph(text[i], v, em, color);
        final adv = _advance(text[i], v) * em * fit;
        final baseline = g.computeDistanceToActualBaseline(TextBaseline.alphabetic);
        canvas.save();
        canvas.translate(x, base - baseline + offset.dy);
        canvas.scale(adv / g.width, 1);
        g.paint(canvas, Offset.zero);
        canvas.restore();
        x += adv + (i < n - 1 ? kerns[i] * em * v / 100 * fit : 0);
      }
      canvas.restore();
    }

    if (w.plate != null) {
      final slip = em * .011 + (1 - part(t, .4, 1)) * em * .03;
      plate(w.plate!, Offset(slip * (row.isEven ? 1 : -.8), slip * .75), part(t, 0, .55, Curves.easeInOutCubic));
    }
    plate(w.color, Offset.zero, part(t, w.plate == null ? 0 : .28, .85, Curves.easeInOutCubic));
  }

  @override
  bool shouldRepaint(_FitPainter old) => old.w != w;
}
