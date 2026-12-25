import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/fit_type.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/press.dart';

/// Two lines of very different size, with the small text hung off centre.
class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> with SingleTickerProviderStateMixin {
  late final _entry = AnimationController(vsync: this, duration: const Duration(milliseconds: 2300));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entry.value = 1;
    } else if (_entry.isDismissed) {
      _entry.forward();
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context);
    return Printed(color: Hue.paper, child: s.wide ? _wide(s) : _narrow(s));
  }

  Widget _first(double cap) => FitType(
    lines: const ['Aryan'], capHeight: cap, gap: 0, descent: cap * .3, color: Hue.black, entry: _entry);

  Widget _last(double cap) => FitType(
    lines: const ['TRIVEDI'], capHeight: cap, gap: 0, color: Hue.black, plate: Hue.red, entry: _entry);

  Widget _wide(Sheet s) {
    final w = s.width, h = s.height.clamp(w * .46, w * .68).toDouble();
    // Any taller and the font runs out of narrow widths.
    final last = (h * .37).clamp(0, w * .235).toDouble(), first = h * .2;
    return SizedBox(
      height: h,
      child: Stack(children: [
        Positioned(left: s.gutter, top: s.gutter * 1.1, width: w * .52, child: _first(first)),
        Positioned(left: w * .8, top: s.gutter * 1.1, child: _links(s, h * .04)),
        Positioned(
          left: w * .335,
          bottom: s.gutter * .9 + last + h * .055,
          width: w * .34,
          child: _tagline(s, 30),
        ),
        Positioned(left: s.gutter, right: s.gutter, bottom: s.gutter * .9, child: _last(last)),
      ]),
    );
  }

  Widget _narrow(Sheet s) => Padding(
    padding: EdgeInsets.fromLTRB(s.gutter, s.gutter, s.gutter, 36 * s.u),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: EdgeInsets.only(right: s.width * .2), child: _first(s.width * .19)),
      SizedBox(height: 34 * s.u),
      Padding(padding: EdgeInsets.only(left: s.width * .53), child: _links(s, 27 * s.u)),
      SizedBox(height: 54 * s.u),
      Padding(padding: EdgeInsets.only(right: 80 * s.u), child: _tagline(s, 27)),
      SizedBox(height: 26 * s.u),
      _last(s.width * .235),
    ]),
  );

  Widget _tagline(Sheet s, double size) => Text(
    'Flutter, TypeScript, and a\u00a0language called\u00a0XIV',
    style: type(size * s.u, wdth: 80, wght: 640, color: Hue.black, height: 1.14),
  );

  Widget _links(Sheet s, double line) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (label, url) in links)
        Press(
          url: url,
          label: label,
          builder: (context, hot) => Padding(
            padding: EdgeInsets.symmetric(vertical: line * .17),
            child: Text(label,
                style: type((line * .72).clamp(16, 26), wdth: 74 + hot * 50, wght: 600,
                        color: Color.lerp(Hue.black, Hue.deepRed, hot)!)
                    .copyWith(decoration: TextDecoration.underline, decorationColor: Hue.black, decorationThickness: 1.5)),
          ),
        ),
    ],
  );
}
