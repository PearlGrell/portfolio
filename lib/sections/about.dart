import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/press.dart';

class About extends StatelessWidget {
  const About({super.key});

  static const _soft = Color(0xFF515961);

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context);
    final body = type(s.small(19), wdth: 76, wght: 500, color: Hue.black, height: 1.38);
    final now = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Right now I’m building a construction ERP at Navicon Infraprojects.',
          style: type((s.wide ? 54 : 38) * s.u, wdth: 76, wght: 800, color: Hue.black, height: 1.03)),
      SizedBox(height: 18 * s.u),
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: s.small(19) * 26),
        child: Text(
          'I’ve been a software engineering intern there since September 2025. The app is called Bautech. '
          'It’s in Flutter, on Supabase and PostgreSQL, and more than 20 on-site staff use it for inventory, '
          'finance and project management.',
          style: body,
        ),
      ),
    ]);
    final before = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _entry(s, body, 'IIIT Ranchi', 'B.Tech in computer science and engineering since August 2024. CGPA 9.13.'),
      _entry(s, body, 'Palisadoes Foundation', 'Open source contributor from June to August 2025. I wrote more than 15 unit and integration tests for Talawa Admin.'),
      SizedBox(height: 12 * s.u),
      for (final (name, year, file) in awards) _award(s, name, year, file),
    ]);
    return Printed(
      color: Hue.paper,
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.gutter, 76 * s.u, s.gutter, 80 * s.u),
        child: s.wide
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 56, child: now),
                const Spacer(flex: 7),
                // Hangs lower than the statement it sits next to.
                Expanded(flex: 37, child: Padding(padding: EdgeInsets.only(top: 120 * s.u), child: before)),
              ])
            : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [now, SizedBox(height: 44 * s.u), before]),
      ),
    );
  }

  Widget _entry(Sheet s, TextStyle body, String place, String what) => Padding(
    padding: EdgeInsets.only(bottom: 22 * s.u),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(place, style: type((s.wide ? 24 : 24) * s.u, wdth: 84, wght: 780, color: Hue.black)),
      SizedBox(height: 4 * s.u),
      Text(what, style: body),
    ]),
  );

  Widget _award(Sheet s, String name, String? year, String? file) {
    Widget row(double hot) => Padding(
      padding: EdgeInsets.symmetric(vertical: 6 * s.u),
      child: Text.rich(TextSpan(
        text: name,
        style: type(s.small(18), wdth: 76, wght: 620, color: Color.lerp(Hue.black, Hue.deepRed, hot)!)
            .copyWith(decoration: file == null ? null : TextDecoration.underline, decorationColor: Hue.black),
        children: [
          if (year != null) TextSpan(text: ' $year',
              style: type(s.small(18), wdth: 72, wght: 500, color: _soft).copyWith(decoration: TextDecoration.none)),
        ],
      )),
    );
    return file == null ? row(0) : Press(url: file, label: '$name, certificate', builder: (_, hot) => row(hot));
  }
}
