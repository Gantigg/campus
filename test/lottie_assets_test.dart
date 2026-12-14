import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:campus_hub/models.dart';

void main() {
  testWidgets('banner Lottie is subtle and inset behind its content',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 300,
          height: 200,
          child: SnowfallBanner(
            decoration: BoxDecoration(color: Colors.pink),
            child: Text('Banner text'),
          ),
        ),
      ),
    );

    final lottieOpacity = tester.widget<Opacity>(
      find.byKey(const ValueKey('snowfall-banner-lottie')),
    );
    final inset = tester.widget<FractionallySizedBox>(
      find
          .ancestor(
            of: find.byKey(const ValueKey('snowfall-banner-lottie')),
            matching: find.byType(FractionallySizedBox),
          )
          .first,
    );

    expect(lottieOpacity.opacity, 0.28);
    expect(inset.widthFactor, 0.9);
    expect(inset.heightFactor, 0.9);
    expect(find.text('Banner text'), findsOneWidget);
  });

  for (final asset in [
    'assets/Let it snow.json',
    'assets/Christmas wind chimes.json',
    'assets/Santa Swing.json',
    'assets/Merry Christmas.json',
  ]) {
    testWidgets('$asset loads as a Lottie composition', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SizedBox(
            width: 300,
            height: 300,
            child: Lottie.asset(asset),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
    });
  }
}
