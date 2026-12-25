import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/in_view.dart';

/// The last year as a seismograph: GitHub kicks up, LeetCode kicks down.
class Activity extends StatefulWidget {
  const Activity({super.key, required this.stats});
  final Stats stats;

  @override
  State<Activity> createState() => _ActivityState();
}

class _ActivityState extends State<Activity> {
  int? _day;

  String _read(int i) {
    final st = widget.stats, d = st.date(i), lc = st.leetcodeDays[st.key(i)];
    final what = [
      if (st.githubDays.containsKey(st.key(i))) 'active on GitHub',
      if (lc != null) '$lc ${lc == 1 ? 'submission' : 'submissions'} on LeetCode',
    ];
    return '${d.day} ${months[d.month - 1]}: ${what.isEmpty ? 'nothing' : what.join(', ')}';
  }

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context), stats = widget.stats;
    final note = type(s.small(20), wdth: 75, wght: 540, color: Hue.black, height: 1.35);
    final rows = s.wide ? 1 : 2, perRow = (stats.days / rows).ceil();
    final block = (s.wide ? 260 : 170) * s.u;

    return Printed(
      color: Hue.paper,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 2, color: Hue.black),
        Padding(
          padding: EdgeInsets.fromLTRB(s.wide ? s.width * .54 : s.gutter, 64 * s.u, s.gutter, 20 * s.u),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Active ${stats.active} of ${stats.days} days',
                style: type((s.wide ? 40 : 36) * s.u, wdth: 80, wght: 800, color: Hue.black, height: 1.05)),
            SizedBox(height: 10 * s.u),
            Text.rich(TextSpan(style: note, children: [
              TextSpan(text: 'Up is GitHub, ${thousands(stats.contributions)} contributions. ',
                  style: const TextStyle(color: Hue.deepRed)),
              TextSpan(text: 'Down is LeetCode, ${thousands(stats.submissions)} submissions.'),
            ])),
            // Keeps its line, so the chart does not jump.
            Text(_day == null ? '' : _read(_day!), style: note.copyWith(fontVariations: const [FontVariation('wdth', 75), FontVariation('wght', 760)])),
          ]),
        ),
        LayoutBuilder(builder: (context, box) {
          final step = box.maxWidth / perRow;
          void at(Offset p) {
            final i = (p.dy ~/ block).clamp(0, rows - 1) * perRow + p.dx ~/ step;
            final d = i >= 0 && i < stats.days ? i : null;
            if (d != _day) setState(() => _day = d);
          }

          return InView(
            duration: const Duration(milliseconds: 2400),
            at: .75,
            builder: (context, run) => MouseRegion(
              onHover: (e) => at(e.localPosition),
              onExit: (_) => setState(() => _day = null),
              child: GestureDetector(
                onTapDown: (e) => at(e.localPosition),
                onHorizontalDragUpdate: (e) => at(e.localPosition),
                child: Semantics(
                  label: '${stats.active} active days in the last year',
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: Size(box.maxWidth, block * rows),
                      painter: _TracePainter(stats, run, _day, perRow, block),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        SizedBox(height: 44 * s.u),
      ]),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter(this.stats, this.run, this.day, this.perRow, this.block) : super(repaint: run);
  final Stats stats;
  final Animation<double> run;
  final int? day;
  final int perRow;
  final double block;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / perRow, half = block * .42;
    final head = run.value * stats.days * 1.04;
    final up = Paint()..color = Hue.red, down = Paint()..color = Hue.black;
    for (var i = 0; i < stats.days && i < head; i++) {
      final x = i % perRow * step, mid = (i ~/ perRow + .5) * block, k = stats.key(i), d = stats.date(i);
      final gh = stats.githubDays[k] ?? 0, lc = stats.leetcodeDays[k] ?? 0;
      // The needle overshoots as it passes, then settles.
      final age = head - i;
      final kick = age > 40 ? 1.0 : 1 - math.exp(-age / 5) * math.cos(age / 3);
      final a = half * gh / 4 * kick, b = half * math.sqrt(math.min(lc, 36)) / 6 * kick;
      final w = step * (i == day ? 1 : .72);
      canvas.drawRect(Rect.fromLTWH(x, mid - 1, step + .5, 2), down);
      if (a > 0) canvas.drawRect(Rect.fromLTWH(x, mid - a, w, a), up);
      if (b > 0) canvas.drawRect(Rect.fromLTWH(x, mid, w, b), down);
      if (i == day) canvas.drawRect(Rect.fromLTWH(x + w / 2 - .75, mid - half, 1.5, half * 2), down);
      if (d.day == 1 && x < size.width - 34) {
        final m = TextPainter(
          text: TextSpan(text: months[d.month - 1], style: type(14, wdth: 72, wght: 600, color: Hue.black, height: 1)),
          textDirection: TextDirection.ltr,
        )..layout();
        m.paint(canvas, Offset(x + 3, mid + half + 3));
        m.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => old.day != day || old.stats != stats || old.block != block;
}
