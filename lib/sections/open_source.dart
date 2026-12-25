import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/in_view.dart';
import 'package:portfolio/widgets/press.dart';

/// Project names set in proportion to the pull requests merged there.
class OpenSource extends StatelessWidget {
  const OpenSource({super.key, required this.stats});
  final Stats stats;

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context);
    final names = stats.merged;
    final title = Text('${stats.mergedTotal} pull requests merged into other people’s projects',
        style: type((s.wide ? 27 : 30) * s.u, wdth: 78, wght: 700, height: 1.02));
    final more = ('${_word(stats.moreProjects)} more', stats.morePrs);

    Widget name((String, int) e, {bool all = false}) => _Name(
      label: e.$1,
      count: e.$2,
      url: mergedUrl(all ? null : e.$1),
      // Area follows the count, so size follows its square root.
      size: math.max((s.wide ? 34.5 : 19) * math.sqrt(e.$2), s.wide ? 54 : 32) * s.u,
    );

    return Printed(
      color: Hue.black,
      strength: .38,
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.gutter, 60 * s.u, s.gutter, 56 * s.u),
        child: s.wide && names.length >= 3
            ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 70, child: _fit(name(names[0]))),
                  const Spacer(flex: 4),
                  Expanded(flex: 26, child: Padding(padding: EdgeInsets.only(top: 18 * s.u), child: title)),
                ]),
                SizedBox(height: 14 * s.u),
                Padding(
                  padding: EdgeInsets.only(left: 76 * s.u),
                  child: _fit(Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [name(names[1]), SizedBox(width: 44 * s.u), name(names[2])],
                  )),
                ),
                SizedBox(height: 22 * s.u),
                _fit(Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (final e in names.skip(3)) ...[name(e), SizedBox(width: 52 * s.u)],
                  name(more, all: true),
                ])),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: EdgeInsets.only(right: 60 * s.u), child: title),
                SizedBox(height: 30 * s.u),
                for (final (i, e) in names.indexed)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12 * s.u, left: const [0.0, 0, 90, 0, 150][i % 5] * s.u),
                    child: _fit(name(e)),
                  ),
                name(more, all: true),
              ]),
      ),
    );
  }

  static Widget _fit(Widget child) =>
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.bottomLeft, child: child);

  static String _word(int n) =>
      const ['no', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten']
          .elementAtOrNull(n) ?? '$n';
}

class _Name extends StatelessWidget {
  const _Name({required this.label, required this.count, required this.url, required this.size});
  final String label, url;
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => InView(
    duration: Duration(milliseconds: 500 + count * 45),
    builder: (context, run) => Press(
      url: url,
      label: '$label, $count pull requests merged',
      builder: (context, hot) => AnimatedBuilder(
        animation: run,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: type(size, wdth: 74, wght: 260 + 420 * Curves.easeOut.transform(run.value),
                    color: Color.lerp(Hue.white, Hue.red, hot)!, height: 1)),
            SizedBox(width: size * .07),
            // Holds its final width while it counts.
            Stack(children: [
              Opacity(opacity: 0, child: Text('$count', style: _n)),
              Text('${math.max(1, (count * run.value).round())}', style: _n),
            ]),
          ],
        ),
      ),
    ),
  );

  TextStyle get _n => type(math.max(16, size * .42), wdth: 80, wght: 760, color: Hue.mute, height: 1.1);
}
