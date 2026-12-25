import 'package:flutter/widgets.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/sections/about.dart';
import 'package:portfolio/sections/activity.dart';
import 'package:portfolio/sections/contact.dart';
import 'package:portfolio/sections/contests.dart';
import 'package:portfolio/sections/designs.dart';
import 'package:portfolio/sections/hero.dart';
import 'package:portfolio/sections/open_source.dart';
import 'package:portfolio/sections/projects.dart';
import 'package:portfolio/theme.dart';
import 'package:portfolio/widgets/grain.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final (stats, _) = await (Stats.bundled(), loadGrain()).wait;
  runApp(Portfolio(stats: stats));
}

class Portfolio extends StatefulWidget {
  const Portfolio({super.key, required this.stats, this.refresh = Stats.latest});

  final Stats stats;
  final Future<Stats?> Function() refresh;

  @override
  State<Portfolio> createState() => _PortfolioState();
}

class _PortfolioState extends State<Portfolio> {
  late Stats _stats = widget.stats;

  @override
  void initState() {
    super.initState();
    widget.refresh().then((s) {
      if (mounted && s != null) setState(() => _stats = s);
    });
  }

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Aryan Trivedi',
    color: Hue.red,
    debugShowCheckedModeBanner: false,
    textStyle: type(16),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
    home: ColoredBox(
      color: Hue.black,
      child: Focus(
        autofocus: true,
        child: SingleChildScrollView(
          primary: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HeroSection(),
              const Projects(),
              Activity(stats: _stats),
              // Neighbours in one ink share a ground, so no seam shows between them.
              ColoredBox(color: Hue.black, child: Column(children: [OpenSource(stats: _stats), const Contests()])),
              const ColoredBox(color: Hue.paper, child: Column(children: [Designs(), About()])),
              const Contact(),
            ],
          ),
        ),
      ),
    ),
  );
}
