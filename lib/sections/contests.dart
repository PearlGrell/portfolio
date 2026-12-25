import 'package:flutter/widgets.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/in_view.dart';

/// Results as a paragraph. The numbers widen as they are read.
class Contests extends StatelessWidget {
  const Contests({super.key});

  static const _copy = [
    ('Knight on LeetCode at ', '1922'),
    ('. Three stars on CodeChef at ', '1643'),
    ('. All India rank ', '34'),
    (' in the Naukri Engineer’s Ring of Honour 2025, and college champion in ', 'round 1'),
    (' of the 2026 one. ', '53rd'),
    (' of more than 8,000 in GSSoC 2025.', ''),
  ];

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context), size = (s.wide ? 50 : 33) * s.u;
    return Printed(
      color: Hue.black,
      strength: .38,
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.wide ? s.width * .2 : s.gutter, 20 * s.u, s.gutter, 90 * s.u),
        child: InView(
          duration: const Duration(milliseconds: 2200),
          at: .75,
          builder: (context, run) => AnimatedBuilder(
            animation: run,
            builder: (context, _) => Text.rich(TextSpan(
              style: type(size, wdth: 72, wght: 520, height: 1.2),
              children: [
                for (final (i, (text, number)) in _copy.indexed) ...[
                  TextSpan(text: text),
                  TextSpan(
                    text: number.replaceAll(' ', '\u00a0'),
                    style: type(size, wdth: 50 + 88 * part(run.value, i * .14, i * .14 + .4), wght: 860, height: 1.2),
                  ),
                ],
              ],
            )),
          ),
        ),
      ),
    );
  }
}
