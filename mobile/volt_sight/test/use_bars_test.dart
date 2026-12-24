import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volt_sight/features/analytics/analytics_models.dart';
import 'package:volt_sight/features/analytics/widgets/use_bars.dart';

void main() {
  testWidgets('the bar chart lays out inside a scrolling list (no layout errors)', (tester) async {
    final data = ChartData([
      for (var d = 1; d <= 25; d++)
        ChartPoint(DateTime(2026, 12, d), d == 3 ? null : d.toDouble(), null, d == 25,
            isInterpolated: d == 7),
    ], 300, 12);

    for (final dir in [TextDirection.ltr, TextDirection.rtl]) {
      await tester.pumpWidget(MaterialApp(
        home: Directionality(
          textDirection: dir,
          child: Scaffold(
            body: ListView(children: [
              Column(children: [
                UseBars(data: data, label: (p) => '${p.periodStart.day}', showLabel: (i) => i % 5 == 0),
                const Text('below'),
              ]),
            ]),
          ),
        ),
      ));
      expect(tester.takeException(), isNull);
      expect(find.text('below'), findsOneWidget);
    }
  });
}
