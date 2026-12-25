import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

/// A link: pointer, keyboard focus, and a value from 0 to 1 while it is hot.
class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.url,
    required this.label,
    required this.builder,
    this.onTap,
  });

  final String url, label;
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, double hot) builder;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _hover = false, _focus = false;

  void _open() {
    if (widget.onTap != null) return widget.onTap!();
    // Paths without a host are files served next to the app.
    launchUrl(Uri.base.resolve(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      link: widget.onTap == null,
      button: widget.onTap != null,
      label: widget.label,
      excludeSemantics: true,
      onTap: _open,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _open()),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _open,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _hover || _focus ? 1 : 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            builder: (context, hot, _) => widget.builder(context, hot),
          ),
        ),
      ),
    );
  }
}

/// The square-cut arrow from the profile's link tiles.
class Arrow extends StatelessWidget {
  const Arrow({super.key, required this.size, required this.color, this.hot = 0});
  final double size, hot;
  final Color color;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(hot * size * .18, -hot * size * .18),
    child: CustomPaint(size: Size.square(size), painter: _ArrowPainter(color)),
  );
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    canvas.drawPath(
      Path()
        ..moveTo(s * .08, s * .92)
        ..lineTo(s * .86, s * .14)
        ..moveTo(s * .16, s * .13)
        ..lineTo(s * .87, s * .13)
        ..lineTo(s * .87, s * .84),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .24,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
