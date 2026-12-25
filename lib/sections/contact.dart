import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/fit_type.dart';
import 'package:portfolio/widgets/grain.dart';
import 'package:portfolio/widgets/in_view.dart';
import 'package:portfolio/widgets/press.dart';

class Contact extends StatefulWidget {
  const Contact({super.key});

  @override
  State<Contact> createState() => _ContactState();
}

class _ContactState extends State<Contact> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(const ClipboardData(text: email));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = Sheet.of(context);
    final cap = s.wide ? s.width * .105 : s.width * .2;
    return Printed(
      strength: .38,
      color: Hue.black,
      child: Padding(
        padding: EdgeInsets.fromLTRB(s.gutter, 56 * s.u, s.gutter, 30 * s.u),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: EdgeInsets.only(right: s.wide ? 420 * s.u : 40 * s.u),
            child: Text('Write to me about an app, a design or a language.',
                style: type((s.wide ? 34 : 28) * s.u, wdth: 80, wght: 700, color: Hue.white, height: 1.1)),
          ),
          SizedBox(height: 44 * s.u),
          Press(
            url: 'mailto:$email',
            label: 'Email $email',
            builder: (context, _) => InView(
              duration: const Duration(milliseconds: 1500),
              builder: (context, run) => FitType(
                lines: s.wide ? const ['aryan.trivedi', '.official@gmail.com'] : const ['aryan', '.trivedi', '.official', '@gmail.com'],
                capHeight: cap,
                gap: cap * .5,
                descent: cap * .32,
                color: Hue.white,
                entry: run,
              ),
            ),
          ),
          SizedBox(height: 34 * s.u),
          Wrap(spacing: 34 * s.u, runSpacing: 14 * s.u, children: [
            _small(s, _copied ? 'Copied' : 'Copy address', '', _copy),
            for (final (label, url) in links) _small(s, label, url, null),
          ]),
          SizedBox(height: 60 * s.u),
          Press(
            url: '$github/portfolio',
            label: 'Source of this site on GitHub',
            builder: (context, hot) => Text(
              'Made with Flutter and set in Anybody. The source is on GitHub.',
              style: type(s.small(16), wdth: 72, wght: 600, color: Hue.white)
                  .copyWith(decoration: hot > .5 ? TextDecoration.underline : null, decorationColor: Hue.white),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _small(Sheet s, String label, String url, VoidCallback? onTap) => Press(
    url: url,
    label: label,
    onTap: onTap,
    builder: (context, hot) => Text(label,
        style: type(s.small(21), wdth: 78 + hot * 14, wght: 740, color: Color.lerp(Hue.white, Hue.red, hot)!)
            .copyWith(decoration: TextDecoration.underline, decorationColor: Hue.white, decorationThickness: 2)),
  );
}
