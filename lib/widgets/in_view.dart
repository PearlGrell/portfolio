import 'package:flutter/widgets.dart';

/// Runs from 0 to 1 once, the first time the widget scrolls into view.
class InView extends StatefulWidget {
  const InView({
    super.key,
    required this.builder,
    this.duration = const Duration(milliseconds: 1100),
    this.at = .86,
  });

  final Widget Function(BuildContext context, Animation<double> t) builder;
  final Duration duration;

  /// Fraction of the viewport height that the top edge has to pass.
  final double at;

  @override
  State<InView> createState() => _InViewState();
}

class _InViewState extends State<InView> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this, duration: widget.duration);
  ScrollPosition? _scroll;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll?.removeListener(_check);
    _scroll = Scrollable.maybeOf(context)?.position;
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
    } else if (_run.isDismissed) {
      _scroll?.addListener(_check);
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  void _check() {
    if (!mounted || !_run.isDismissed) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height * widget.at) {
      _scroll?.removeListener(_check);
      _run.forward();
    }
  }

  @override
  void dispose() {
    _scroll?.removeListener(_check);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _run);
}

/// Eased progress of one part of a longer animation.
double part(double t, double from, double to, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));
