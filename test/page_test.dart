import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/data.dart';
import 'package:portfolio/main.dart';

void main() {
  final stats = Stats.parse(File('assets/data/stats.json').readAsStringSync());

  setUpAll(() async {
    // Real letter widths, so an overflow here is an overflow in the browser.
    for (final (family, file) in [('Anybody', 'anybody'), ('SpaceMono', 'space-mono')]) {
      final bytes = File('assets/fonts/$file.ttf').readAsBytesSync();
      await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  test('stats add up', () {
    expect(stats.mergedTotal, stats.merged.fold(stats.morePrs, (n, e) => n + e.$2));
    expect(stats.active, inInclusiveRange(1, stats.days));
  });

  for (final size in const [Size(320, 640), Size(390, 844), Size(834, 1112), Size(1440, 900), Size(2560, 1300)]) {
    testWidgets('lays out at ${size.width.toInt()} wide', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(Portfolio(stats: stats, refresh: () async => null));
      for (var i = 0; i < 30; i++) {
        await tester.drag(find.byType(SingleChildScrollView), Offset(0, -size.height * .8), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }
}
